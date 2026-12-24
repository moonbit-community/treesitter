#!/bin/sh
# Check the library in parallel/ with real workers, natively and on WebAssembly.
set -eu
cd "$(dirname "$0")/.."
if [ $# -eq 0 ]; then
  set -- native wasm
fi
for target in "$@"; do
  out=$(moon run --target "$target" parallel/check)
  echo "$out"
  # What the job prints in a worker comes out here, once.
  for text in 'a line' 'no end' 'parallel check passed'; do
    if [ "$(echo "$out" | grep -c -F "$text")" -ne 1 ]; then
      echo "not printed once on $target: $text" >&2
      exit 1
    fi
  done
done
