#!/bin/sh
# Build the linter, run its rule tests and exercise its command line: natively
# as `treesitter-lint`, and on WebAssembly as `sgrep`, the way `moonx` runs it.
set -eu
cd "$(dirname "$0")/../.."
if [ $# -eq 0 ]; then
  sh tools/lint/check.sh native
  exec sh tools/lint/check.sh wasm
fi
case $1 in
  native)
    moon build --target native --release lint/cmd/treesitter-lint
    lint=$PWD/_build/native/release/build/moonbit-community/treesitter-lint/cmd/treesitter-lint/treesitter-lint.exe
    run() { "$lint" "$@"; }
    ;;
  wasm)
    moon build --target wasm --release sgrep
    lint=$PWD/_build/wasm/release/build/moonbit-community/sgrep/sgrep.wasm
    run() { moonrun "$lint" -- "$@"; }
    ;;
  *)
    echo "usage: check.sh [native|wasm]" >&2
    exit 2
    ;;
esac
rules=$PWD/lint/tests/ocaml

work=$(mktemp -d "${TMPDIR:-/tmp}/treesitter-lint.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

# Run the linter and compare its exit status: expect STATUS ARGUMENTS...
expect() {
  expected=$1
  shift
  status=0
  run "$@" > "$work/out" 2> "$work/err" || status=$?
  if [ "$status" -ne "$expected" ]; then
    echo "$lint $*: status $status instead of $expected" >&2
    cat "$work/out" "$work/err" >&2
    exit 1
  fi
}

# The output or the errors have to contain a text.
contains() {
  if ! grep -F -q -e "$2" "$work/$1"; then
    echo "missing in the output: $2" >&2
    cat "$work/$1" >&2
    exit 1
  fi
}

run test "$rules"

cd "$work"
mkdir -p src/_build broken
printf 'let a = [1] @ b\nlet \303\251 = [2] @ f ([3] @ c)\n' > src/a.ml
printf 'val a : int\n' > src/a.mli
printf 'let a = [1] @ b\n' > src/_build/a.ml
printf 'let = = [1] @ b\n' > broken/a.ml
cp "$rules/simplify.yaml" rules.yaml

expect 1 scan -c rules.yaml src
contains out "src/a.ml:2:9: info: Use \`::\` instead of \`@\` with one element [append-singleton]"
contains err "3 findings from 3 rules in 2 files"
expect 1 scan -c rules.yaml --json src
contains out '"check_id": "append-singleton"'
expect 0 scan -l ocaml -e 'nothing' src
expect 1 scan -l ocaml -e '[$X]' src
contains out 'src/a.ml:1:9'

# Incomplete results.
expect 0 scan -c rules.yaml broken
contains err 'broken/a.ml:1:5: warning: syntax error'
expect 2 scan -c rules.yaml --strict broken
expect 2 scan -c rules.yaml missing
contains err 'missing: error: No such file or directory'
expect 2 scan -c missing.yaml src
expect 2 scan src
expect 2 scan --json -l ocaml -e '((' src
contains out '"type": "Usage error"'
expect 2 scan -c rules.yaml --max-steps 0 src
expect 2 scan -l cobol -e x src
expect 2 scan -l ocaml -e '((' src
expect 2 scan -l ocaml -e '[...; $X; ...] @ $Y' --max-steps 3 src
contains err 'took more than 3 steps'
sed 's/pattern: "\[/pattern-regex: "[/' rules.yaml > unsupported.yaml
expect 2 scan -c unsupported.yaml src
contains err '`pattern-regex` is not supported'
expect 0 scan -c rules.yaml --max-target-bytes 5 src
contains err 'larger than 5 bytes'

# Fixes: nested ones take two runs.
cp src/a.ml before.ml
expect 1 scan -c rules.yaml --autofix --dryrun src
cmp src/a.ml before.ml
expect 1 scan -c rules.yaml --autofix src
expect 1 scan -c rules.yaml --autofix src
expect 0 scan -c rules.yaml src
printf 'let a = 1 :: b\nlet \303\251 = 2 :: f (3 :: c)\n' > after.ml
cmp src/a.ml after.ml

# --disable-nosem also applies to fixes.
printf 'let a = [1] @ b (* nosemgrep *)\n' > nosem.ml
expect 0 scan -c rules.yaml --autofix nosem.ml
expect 1 scan -c rules.yaml --autofix --disable-nosem nosem.ml
expect 0 scan -c rules.yaml --disable-nosem nosem.ml

# A failing rule test, and one about an unknown rule.
printf '(* ruleid: append-singleton *)\nlet a = b\n' > rules.ml
expect 1 test rules.yaml
contains out 'annotated with `ruleid`, but not reported'
printf '(* ruleid: unknown *)\nlet a = b\n' > rules.ml
expect 2 test rules.yaml

echo "lint check passed ($1)"
