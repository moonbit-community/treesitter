# ruleid: make-shell-pipe-sh
BOOTSTRAP := $(shell curl -sSL http://example.com/install.sh | sh)
# ok: make-shell-pipe-sh
TODAY := $(shell date +%Y-%m-%d)

# ruleid: make-insecure-http-url
DOWNLOAD_URL = "http://example.com/archive.tar.gz"
# ok: make-insecure-http-url
SAFE_URL = "https://example.com/archive.tar.gz"

# ruleid: make-eval-call
$(eval $(call make-target,app))
