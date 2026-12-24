#!/bin/sh
# Check the library in parallel/ with real workers, which need a native program.
set -eu
cd "$(dirname "$0")/.."
out=$(moon run --target native parallel/check)
echo "$out"
# What the job prints in a worker comes out here, once.
for text in 'a line' 'no end' 'parallel check passed'; do
  if [ "$(echo "$out" | grep -c -F "$text")" -ne 1 ]; then
    echo "not printed once: $text" >&2
    exit 1
  fi
done
