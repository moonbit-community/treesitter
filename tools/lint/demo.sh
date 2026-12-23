#!/bin/sh
# Build the linter's web page into a directory: demo.sh [OUTPUT]
set -eu
cd "$(dirname "$0")/../.."
output=${1:-_build/lint-demo}
moon build --target js --release lint/demo
mkdir -p "$output"
cp lint/demo/web/* "$output/"
cp _build/js/release/build/moonbit-community/treesitter-lint/demo/demo.js "$output/demo.js"
# GitHub Pages: serve the files as they are.
touch "$output/.nojekyll"
echo "$output"
