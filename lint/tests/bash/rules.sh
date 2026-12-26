#!/usr/bin/env bash

# ruleid: curl-pipe-shell
curl -fsSL https://example.com/install.sh | bash

# ok: curl-pipe-shell
curl -fsSL https://example.com/install.sh -o install.sh

# ruleid: dynamic-eval
eval "$USER_CMD"

# ruleid: dynamic-eval
eval $USER_CMD

# ok: dynamic-eval
eval "echo hello"

# ruleid: dangerous-rm-rf
rm -rf $BUILD_DIR

# ok: dangerous-rm-rf
rm -rf "/tmp/safe-build"

# ruleid: global-ifs-assignment
IFS=","

# ruleid: useless-cat-pipe
cat data.txt | grep pattern

# ok: useless-cat-pipe
grep pattern < data.txt
