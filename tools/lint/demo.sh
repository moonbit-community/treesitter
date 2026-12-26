#!/bin/sh
# Build the linter's web page into a directory: demo.sh [OUTPUT]
set -eu
from=$PWD
cd "$(dirname "$0")/../.."
case ${1:-} in
  '') output=$PWD/_build/lint-demo ;;
  /*) output=$1 ;;
  *) output=$from/$1 ;;
esac
moon build --target js --release lint/demo
moon build --target js --release lint/demo/cst
moon build --target js --release lint/demo/highlight
mkdir -p "$output"
cp lint/demo/web/* "$output/"
cp _build/js/release/build/moonbit-community/treesitter-lint/demo/demo.js "$output/demo.js"
cp _build/js/release/build/moonbit-community/treesitter-lint/demo/cst/cst.js "$output/cst-engine.js"
moon run --target wasm --target-dir _build/export-grammars tools/lint/export_grammars.mbtx -- "$output/grammars"
# The tokenizers come with a license to keep.
{
  echo '/*'
  cat .mooncakes/bobzhang/codemirror-lang/LICENSE
  echo '*/'
  cat _build/js/release/build/moonbit-community/treesitter-lint-highlight/treesitter-lint-highlight.js
} > "$output/highlight.js"
# GitHub Pages: serve the files as they are.
touch "$output/.nojekyll"
echo "$output"
