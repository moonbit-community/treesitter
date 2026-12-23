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
mkdir -p "$output"
cp lint/demo/web/* "$output/"
cp _build/js/release/build/moonbit-community/treesitter-lint/demo/demo.js "$output/demo.js"
# GitHub Pages: serve the files as they are.
touch "$output/.nojekyll"
echo "$output"
