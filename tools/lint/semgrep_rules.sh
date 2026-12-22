#!/bin/sh
# Run the OCaml rules of semgrep-rules against their own annotated files. The
# repository is fetched into .repos: its licence (Semgrep Rules License v1.0)
# does not allow a copy here.
set -eu
cd "$(dirname "$0")/../.."
revision=bcee624f7732fd29d7fea9a3256a4aa9d3a9bbe3
rules=.repos/semgrep-rules
if [ ! -d "$rules/.git" ]; then
  git clone --quiet --filter=blob:none --no-checkout \
    https://github.com/semgrep/semgrep-rules "$rules"
fi
git -C "$rules" cat-file -e "$revision^{commit}" 2> /dev/null ||
  git -C "$rules" fetch --quiet origin "$revision"
git -C "$rules" sparse-checkout set ocaml
git -C "$rules" checkout --quiet "$revision"
moon build --target native --release lint/cmd/treesitter-lint
_build/native/release/build/moonbit-community/treesitter-lint/cmd/treesitter-lint/treesitter-lint.exe test "$rules/ocaml"
