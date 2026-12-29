#!/bin/sh
# Type-check every backend, run the test suites and exercise the CLI on the
# examples. The differential checks against upstream are separate
# (tools/oracle/oracle_setup.sh, tools/oracle/oracle.sh, tools/oracle/diff_cli.sh).
#
# Usage: sh tools/check.sh [wasm|js|native]
#   wasm    what needs no C compiler: formatting, types on every backend, and
#           the tests (the CLI's, the loader's and the ported upstream suites
#           too) and the linter on WebAssembly. It is the one to run while
#           working on anything; `moon test --target wasm PACKAGE` takes a
#           second or two.
#   js      the tests on JavaScript and Wasm GC.
#   native  the native tests, the native CLI on the examples and the native
#           linter. The few tests that only run natively say why.
# Without an argument, all of them.
set -eu
cd "$(dirname "$0")/.."
case ${1:-all} in
  all)
    sh tools/check.sh wasm
    sh tools/check.sh js
    exec sh tools/check.sh native
    ;;
  wasm)
    moon fmt --check
    moon fmt --check examples/*/grammar.mbtx examples/quoted/src/scanner.mbtx tools/lint/export_grammars.mbtx
    moon check --target all --deny-warn --warn-list +unnecessary_annotation
    moon test --target wasm --deny-warn
    # The web page of the linter has no other target.
    moon test --target js --deny-warn lint/demo
    moon test --target js --deny-warn lint/demo/cst
    moon test --target js --deny-warn lint/demo/highlight
    moon check --target wasm --deny-warn --target-dir _build/export-grammars tools/lint/export_grammars.mbtx
    for script in examples/*/grammar.mbtx examples/quoted/src/scanner.mbtx; do
      moon check --target wasm --deny-warn --warn-list +unnecessary_annotation --target-dir _build/examples-check "$script"
    done
    sh tools/parallel_check.sh wasm
    sh tools/lint/check.sh wasm
    echo "check passed (wasm)"
    exit
    ;;
  js)
    moon test --target js --deny-warn
    moon test --target wasm-gc --deny-warn
    echo "check passed (js)"
    exit
    ;;
  native) ;;
  *)
    echo "usage: check.sh [wasm|js|native]" >&2
    exit 2
    ;;
esac
moon test --target native --deny-warn
moon build --target native --release treesitter_cli/cmd/treesitter
ts=$PWD/_build/native/release/build/moonbit-community/treesitter-cli/cmd/treesitter/treesitter.exe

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

sh tools/parallel_check.sh native
sh tools/lint/check.sh native

echo "check passed (native)"
