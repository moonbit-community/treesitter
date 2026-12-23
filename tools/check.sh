#!/bin/sh
# Type-check every backend, run the test suites and exercise the CLI on the
# examples. The differential checks against upstream are separate
# (tools/oracle/oracle_setup.sh, tools/oracle/oracle.sh, tools/oracle/diff_cli.sh).
set -eu
cd "$(dirname "$0")/.."
moon fmt --check
moon fmt --check examples/*/grammar.mbtx examples/quoted/src/scanner.mbtx
moon check --target all --deny-warn --warn-list +unnecessary_annotation
moon test --target native --deny-warn
moon test --target js --deny-warn
moon test --target wasm-gc --deny-warn
moon build --target native --release cmd/treesitter
ts=$PWD/_build/native/release/build/moonbit-community/treesitter/cmd/treesitter/treesitter.exe

work=$(mktemp -d "${TMPDIR:-/tmp}/treesitter-check.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work/config" "$work/cache"
export TREE_SITTER_DIR="$work/config"
export XDG_CACHE_HOME="$work/cache"

# Grammars written in MoonBit (.mbtx), one of them with a MoonBit scanner.
for example in arithmetic json quoted; do
  cp -R "examples/$example" "$work/$example"
  (
    cd "$work/$example"
    "$ts" generate grammar.mbtx
    test -f src/parser.c && test -f src/node-types.json && test -f src/language.json
    if [ -d test/corpus ]; then "$ts" test; fi
  )
done
(
  cd "$work/json"
  "$ts" parse sample.json
  "$ts" query highlights.scm sample.json > /dev/null
  "$ts" highlight --html sample.json > "$work/json.html"
  test -s "$work/json.html"
  "$ts" build -o "$work/json_language.mbt" .
  test -s "$work/json_language.mbt"
)
(
  cd "$work/quoted"
  "$ts" parse sample.quoted
)

sh tools/lint/check.sh

echo "check passed"
