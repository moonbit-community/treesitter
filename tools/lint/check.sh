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
    linter() { "$lint" "$@"; }
    # What is started as a worker, with which arguments.
    program=$lint
    worker=--parallel-worker
    ;;
  wasm)
    moon build --target wasm --release sgrep
    lint=$PWD/_build/wasm/release/build/moonbit-community/sgrep/sgrep.wasm
    program=$(command -v moonrun)
    linter() { "$program" "$lint" -- "$@"; }
    worker="$lint -- --parallel-worker"
    ;;
  *)
    echo "usage: check.sh [native|wasm]" >&2
    exit 2
    ;;
esac
run() { linter "$@"; }
rules=$PWD/lint/tests/ocaml
version=$(sed -n 's/^version = "\(.*\)"/\1/p' lint/moon.mod)

work=$(mktemp -d "${TMPDIR:-/tmp}/treesitter-lint.XXXXXX")
writer=
trap 'rm -rf "$work"; [ -z "$writer" ] || kill "$writer"' EXIT HUP INT TERM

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

# They must not contain it.
lacks() {
  if grep -F -q -e "$2" "$work/$1"; then
    echo "not expected in the output: $2" >&2
    cat "$work/$1" >&2
    exit 1
  fi
}

run test "$rules" "$PWD/lint/tests/moonbit"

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

# Each rule runs on the files of its language.
mkdir mixed
cp src/a.ml mixed
printf 'fn main {\n  println([1])\n}\n' > mixed/a.mbt
printf 'package "a/b"\n\npub fn f(Int) -> Unit\n' > mixed/pkg.mbti
printf 'fn main {\n  println(2)\n}\n' > mixed/a.mbtx
expect 1 scan -c rules.yaml mixed
contains err '3 findings from 3 rules in 1 file'
expect 1 scan -l moonbit -e 'println($X)' mixed
contains err '2 findings from 1 rule in 3 files'
contains out 'mixed/a.mbt:2:3'
contains out 'mixed/a.mbtx:2:3'
expect 1 scan -l mbt -e 'fn $F(...) -> Unit' mixed
contains out 'mixed/pkg.mbti:3:1'
expect 2 scan -l moonbit -e 'println(' mixed
cat > println.yaml <<'EOF'
rules:
  - id: println
    message: println
    severity: INFO
    languages: [moonbit]
    pattern: println($X)
EOF
expect 1 scan -c rules.yaml -c println.yaml mixed
contains err '5 findings from 4 rules in 4 files'

# A file of a language without rules is not even read: its syntax errors and
# its size do not matter.
mkdir other
printf 'let a = b\n' > other/a.ml
printf 'fn main { let = }\n' > other/a.mbt
expect 0 scan -c rules.yaml --strict other
contains err '0 findings from 3 rules in 1 file'
lacks err 'a.mbt'
expect 0 scan -c rules.yaml --max-target-bytes 12 other
lacks err 'skipped'
expect 0 scan -c rules.yaml --exclude '*.mbt' other
lacks err 'left out'
# It is when there are rules for both.
expect 2 scan -c rules.yaml -c println.yaml --strict other
contains err 'other/a.mbt:1:11: warning: syntax error'
# The other way round.
printf 'let = = b\n' > other/a.ml
printf 'fn main {\n  println(1)\n}\n' > other/a.mbt
expect 1 scan -l moonbit -e 'println($X)' --strict other
contains err '1 finding from 1 rule in 1 file'
lacks err 'a.ml'
# A file given by name is listed, and not read either: this one is broken.
expect 0 scan -l moonbit -e 'println($X)' --strict other/a.ml
contains err '0 findings from 1 rule in 0 files; skipped 1 file'
contains err 'skipped other/a.ml: no rule for `ocaml`'
expect 0 scan -c rules.yaml --json other/a.mbt
contains out '"path": "other/a.mbt"'
printf 'a\n' > other/a.txt
expect 0 scan -c rules.yaml other/a.txt
contains err 'skipped other/a.txt: unknown language'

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
# Many matches inside many others: each needs a few steps, not one for each of
# the others.
i=0
while [ $i -lt 1000 ]; do
  echo 'let f x = match x with Some y -> List.length y = 0 | None -> List.length x = 0'
  i=$((i + 1))
done > many.ml
cat > many.yaml <<'EOF'
rules:
  - id: inside
    message: inside
    severity: INFO
    languages: [ocaml]
    patterns:
      - pattern: List.length $X = 0
      - pattern-inside: match $Y with Some $Z -> ... | None -> ...
  - id: not-inside
    message: not inside
    severity: INFO
    languages: [ocaml]
    patterns:
      - pattern: List.length $X = 0
      - pattern-not-inside: let g = ...
      - pattern-not: List.length y = 0
      - pattern-not-inside: List.length y
EOF
expect 1 scan -c many.yaml --max-steps 200000 many.ml
contains err '3000 findings from 2 rules in 1 file'
sed 's/pattern: "\[/pattern-regex: "[/' rules.yaml > unsupported.yaml
expect 2 scan -c unsupported.yaml src
contains err '`pattern-regex` is not supported'
expect 0 scan -c rules.yaml --max-target-bytes 5 src
contains err 'larger than 5 bytes'

# A bad command line.
expect 2
contains err 'Usage: treesitter-lint <command>'
expect 2 unknown
expect 2 scan --unknown
expect 2 scan -c
expect 2 scan -c rules.yaml -l ocaml -e x src
expect 2 scan -e x src
expect 2 scan -l ocaml src
expect 2 scan -c rules.yaml --dryrun src
expect 2 scan -c rules.yaml -o a -o b src
expect 2 scan -c rules.yaml --max-steps x src
expect 0 --help
contains out 'Check rules against annotated files'
expect 0 scan --help
contains out '--config <config>'

# What to check. The files of a project: a repository with ignore files.
mkdir -p repo/.git repo/src/gen repo/src/ppx repo/vendor repo/bench repo/lib/test
for f in src/a src/b_test src/gen/a src/ppx/a vendor/a bench/a lib/a lib/test/a; do
  printf 'let a = [1] @ b\n' > "repo/$f.ml"
done
printf 'vendor/\n' > repo/.gitignore
printf '# generated\n:include more.txt\n*_test.ml\n**/test/\n' > repo/.semgrepignore
printf '/bench\n' > repo/more.txt
printf '/gen\n' > repo/src/.semgrepignore

# The files with findings have to be these: found NAMES...
found() {
  printf '%s\n' "$@" > "$work/expected"
  sed -n 's/^\([^ ]*\.ml\):[0-9].*/\1/p' "$work/out" > "$work/actual"
  if ! cmp -s "$work/expected" "$work/actual"; then
    echo "findings in other files than expected:" >&2
    diff "$work/expected" "$work/actual" >&2 || true
    exit 1
  fi
}

expect 1 scan -c rules.yaml repo
found repo/lib/a.ml repo/src/a.ml repo/src/ppx/a.ml
contains err 'left out 5 paths by ignore files or --exclude'
expect 1 scan -c rules.yaml --no-git-ignore repo
found repo/lib/a.ml repo/src/a.ml repo/src/ppx/a.ml repo/vendor/a.ml
expect 1 scan -c rules.yaml --exclude ppx --exclude '/lib/*.ml' repo
found repo/src/a.ml
# The ignore files around a directory count, but not for a file given by name.
expect 1 scan -c rules.yaml repo/src
found repo/src/a.ml repo/src/ppx/a.ml
expect 0 scan -c rules.yaml repo/vendor repo/src/gen
contains err 'left out 2 paths'
expect 1 scan -c rules.yaml repo/src/b_test.ml repo/vendor/a.ml
found repo/src/b_test.ml repo/vendor/a.ml
expect 0 scan -c rules.yaml --exclude '*_test.ml' repo/src/b_test.ml
# What is excluded is not even looked into.
printf ':unknown\n' > repo/bench/.semgrepignore
expect 0 scan -c rules.yaml --exclude /bench repo/bench
rm repo/bench/.semgrepignore
expect 2 scan -c rules.yaml --exclude / repo
contains err 'is empty'
printf ':unknown\n' > repo/lib/.semgrepignore
expect 2 scan -c rules.yaml repo
contains err 'unknown directive'
# An included file counts where it is included.
printf '*.ml\n:include keep.txt\n' > repo/lib/.semgrepignore
printf '!a.ml\n' > repo/lib/keep.txt
printf 'let a = [1] @ b\n' > repo/lib/b.ml
expect 1 scan -c rules.yaml repo/lib
found repo/lib/a.ml
# Also when that is the .gitignore, which may be missing.
printf '!b.ml\n:include .gitignore\n' > repo/lib/.semgrepignore
expect 1 scan -c rules.yaml repo/lib
found repo/lib/a.ml repo/lib/b.ml
printf 'b.ml\n' > repo/lib/.gitignore
expect 1 scan -c rules.yaml repo/lib
found repo/lib/a.ml
for line in ':include ' ':include'; do
  printf '%s\n' "$line" > repo/lib/.semgrepignore
  expect 2 scan -c rules.yaml repo/lib
  contains err '`:include` without a file'
done
# Reading these would never end.
mkfifo pipe
for file in /dev/zero ../../pipe; do
  rm -f repo/lib/.semgrepignore
  ln -s "$file" repo/lib/.semgrepignore
  expect 2 scan -c rules.yaml repo/lib
  contains err 'not a regular file'
done
rm repo/lib/.semgrepignore pipe
printf ':include ../../../../../../../../../../../../dev/zero\n' > repo/lib/.semgrepignore
expect 2 scan -c rules.yaml repo/lib
# --no-git-ignore is also about a .gitignore somewhere else.
printf ':include ../lib/.gitignore\n' > repo/lib/.semgrepignore
printf 'b.ml\n' > repo/lib/.gitignore
expect 1 scan -c rules.yaml --no-git-ignore repo/lib
found repo/lib/a.ml repo/lib/b.ml
# Git does not read a .gitignore that is a link.
mv repo/lib/.gitignore repo/lib/patterns
ln -s patterns repo/lib/.gitignore
: > repo/lib/.semgrepignore
expect 1 scan -c rules.yaml repo/lib
found repo/lib/a.ml repo/lib/b.ml
rm repo/lib/.gitignore repo/lib/patterns
# A byte order mark is not part of the first pattern.
for file in .gitignore .semgrepignore; do
  rm repo/lib/.semgrepignore
  printf '\357\273\277b.ml\n' > "repo/lib/$file"
  expect 1 scan -c rules.yaml repo/lib
  found repo/lib/a.ml
  printf '' > repo/lib/.gitignore
  printf '' >> repo/lib/.semgrepignore
done
# A `:` is nothing special in a .gitignore.
printf ':include\t.gitignore\n' > repo/lib/.semgrepignore
printf ':a\nb.ml\n' > repo/lib/.gitignore
expect 1 scan -c rules.yaml repo/lib
found repo/lib/a.ml
rm repo/lib/.semgrepignore repo/lib/.gitignore repo/lib/b.ml

# `paths` of rules are relative to the repository, wherever the scan starts.
cat > paths.yaml <<'EOF'
rules:
  - id: append
    message: append
    severity: INFO
    languages: [ocaml]
    pattern: "[$X] @ $L"
    paths:
      include: [/src]
      exclude: ["/src/ppx/**"]
EOF
expect 1 scan -c paths.yaml repo
found repo/src/a.ml
(cd repo/src && expect 1 scan -c ../../paths.yaml . && found a.ml)
expect 0 scan -c paths.yaml repo/src/ppx/a.ml
# Without a repository each path is a root, and one of them is enough.
mkdir -p plain/src
cp repo/src/a.ml plain/src
(cd plain && expect 1 scan -c ../paths.yaml src . && found src/a.ml)
(cd plain && expect 1 scan -c ../paths.yaml . src && found src/a.ml)
rm -r plain
# A file that is not for any rule is not even read.
printf 'let = =\n' > repo/lib/broken.ml
expect 1 scan -c paths.yaml --strict repo
# Nor when only rules for another language would take it.
expect 1 scan -c paths.yaml -c println.yaml --strict repo
rm repo/lib/broken.ml

# Results in a file.
expect 1 scan -c rules.yaml --json --output report.json src
contains report.json '"check_id": "append-singleton"'
test ! -s out
expect 1 scan -c rules.yaml -o report.txt src
contains report.txt '[append-singleton]'
cp report.txt before.txt
expect 2 scan -c rules.yaml -o report.txt --exclude / src
cmp report.txt before.txt
expect 2 scan -c rules.yaml -o missing/report.txt src
contains err 'missing/report.txt: error: No such file or directory'

run --version > out
contains out " $version"

# Several files at a time: the results are the same, in the same order.
mkdir jobs
i=0
while [ $i -lt 40 ]; do
  printf 'let a = [%s] @ b\n' $i > jobs/$i.ml
  i=$((i + 1))
done
printf 'let = = [1] @ b\n' > jobs/7.ml
printf 'let a = 1 (* %080d *)\n' 0 > jobs/8.ml
cat > numbers.yaml <<'EOF'
rules:
  - id: numbers
    message: numbers of $X
    severity: INFO
    languages: [ocaml]
    pattern: "[$X] @ $L"
    fix: "$X :: $L"
    metadata: {a: 1.50, b: 12345678901234567890, c: [1e3, "\u00e9"]}
EOF
# same STATUS ARGUMENTS...
same() {
  expected=$1
  shift
  expect "$expected" scan --jobs 1 "$@"
  cp out out.1
  cp err err.1
  for jobs in 2 5 100; do
    expect "$expected" scan --jobs $jobs "$@"
    cmp out.1 out
    cmp err.1 err
  done
  expect "$expected" scan "$@"
  cmp out.1 out
  cmp err.1 err
}
same 1 -c rules.yaml -c numbers.yaml --max-target-bytes 60 jobs jobs/8.ml other/a.txt
contains err 'jobs/7.ml:1:5: warning: syntax error'
contains err 'skipped jobs/8.ml: larger than 60 bytes'
contains err 'skipped other/a.txt: unknown language'
same 1 -c rules.yaml -c numbers.yaml --max-target-bytes 60 --json jobs jobs/8.ml other/a.txt
contains out '"b": 12345678901234567890'
same 2 -c numbers.yaml --max-steps 3 jobs
same 2 -c rules.yaml --strict jobs
same 1 -l ocaml -e '[$X] @ $L' jobs
same 1 -c numbers.yaml --autofix --dryrun jobs
expect 2 scan -c rules.yaml --jobs 0 jobs
expect 2 scan -c rules.yaml --jobs x jobs
# The rules can come from a pipe, which can be read only once.
mkfifo rules.fifo
cat numbers.yaml > rules.fifo &
writer=$!
expect 1 scan --jobs 3 -c rules.fifo jobs
wait $writer
writer=
contains err '38 findings from 1 rule in 40 files'
# Run the linter so that its workers are another program: as PROGRAM ARGUMENTS...
mkdir bin
as() {
  name=$1
  shift
  if [ "$program" = "$lint" ]; then
    # It is started again by its own name.
    bash -c 'exec -a "$0" "$@"' "$name" "$lint" "$@"
  else
    # `moonrun` is started, from the PATH.
    ln -s -f "$name" bin/moonrun
    PATH=$work/bin:/usr/bin:/bin "$program" "$lint" -- "$@"
  fi
}
cat > counted <<EOF
#!/bin/sh
echo "\$*" >> "$work/started"
exec "$program" "\$@"
EOF
chmod +x counted
run() { as "$work/counted" "$@"; }
expect 1 scan --jobs 3 -c numbers.yaml jobs
cmp - started <<EOF
$worker
$worker
$worker
EOF
# When that is another program, or one that is not there, it does all by itself.
run() { as "$work/not-there" "$@"; }
same 1 -c numbers.yaml jobs
printf '#!/bin/sh\necho hello\n' > another
chmod +x another
run() { as "$work/another" "$@"; }
same 1 -c numbers.yaml jobs
# What a worker says first, and when it is ready (parallel/message.mbt).
printf '\036"moonbit-community/parallel 1"\n' > greeting
# One that ends in the middle costs the file it was at, and is replaced.
cat > failing <<EOF
#!/bin/sh
cat "$work/greeting"
read -r rules
cat "$work/greeting"
read -r file
: > "$work/failed"
exit 3
EOF
chmod +x failing
run() { as "$work/failing" "$@"; }
expect 2 scan --jobs 2 -c numbers.yaml jobs/1.ml jobs/2.ml jobs/3.ml
contains err 'jobs/1.ml: error: its process exited with status 3'
contains err 'jobs/3.ml: error: its process exited with status 3'
contains err '0 findings from 1 rule in 0 files'
# The others go on, and the order stays: only the first one fails here.
cat > once <<EOF
#!/bin/sh
# Not with mkdir: that of uutils succeeds for two at the same time.
if (set -C; : > "$work/once.lock") 2> /dev/null; then exec "$work/failing"; fi
# Leave a file for it.
while [ ! -e "$work/failed" ]; do sleep 0.1; done
exec "$program" "\$@"
EOF
chmod +x once
rm failed
run() { as "$work/once" "$@"; }
expect 2 scan --jobs 2 -c numbers.yaml jobs/?.ml
contains err 'exited with status 3'
contains err ' in 9 files'
grep -o '^jobs/[0-9]*' out | sort -u > found
grep -o '^jobs/[0-9]*' out | uniq | cmp - found
# One that ends before it has read the rules is not used.
printf '#!/bin/sh\ncat "%s"\n' "$work/greeting" > early
chmod +x early
run() { as "$work/early" "$@"; }
same 1 -c numbers.yaml jobs
# One that goes on without an answer is ended.
cat > silent <<EOF
#!/bin/sh
cat "$work/greeting"
read -r rules
cat "$work/greeting"
read -r file
exec sleep 60 > /dev/null
EOF
chmod +x silent
run() { as "$work/silent" "$@"; }
expect 2 scan --jobs 2 -c numbers.yaml jobs/1.ml jobs/2.ml
contains err 'jobs/2.ml: error: its process gave no answer'
run() { linter "$@"; }
# Fixing goes on in one process, as here where both paths are one file.
printf 'let a = [1] @ ([2] @ b)\n' > jobs/0.ml
ln -s 0.ml jobs/00.ml
expect 1 scan --jobs 8 -c numbers.yaml --autofix jobs
printf 'let a = 1 :: (2 :: b)\n' | cmp - jobs/0.ml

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
