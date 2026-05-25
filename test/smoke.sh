#!/usr/bin/env bash
# Smoke-tests the custom Caddy image:
#   1. the binary runs,
#   2. the Cloudflare DNS provider module is compiled in,
#   3. a Caddyfile using `dns cloudflare` adapts cleanly (proves the plugin's
#      Caddyfile unmarshaler is wired, not just the module registration).
#
# Wired into both publish.yml and weekly-rebuild.yml before the multi-arch push.
# Runs on the CI host (not inside the container); we drive the image via
# `docker run`. The upstream caddy image has no ENTRYPOINT (its CMD is
# `caddy run …`), so each invocation passes `caddy` explicitly as the command.
set -euo pipefail

IMAGE="${1:-smoke-test:latest}"
FIXTURE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

run() { docker run --rm "$IMAGE" caddy "$@"; }

echo "==> caddy version"
run version

echo "==> dns.providers.cloudflare module present"
if run list-modules | grep -q '^dns.providers.cloudflare$'; then
  echo "ok: dns.providers.cloudflare"
else
  echo "FAIL: dns.providers.cloudflare module missing from the build"
  exit 1
fi

echo "==> Caddyfile with 'dns cloudflare' adapts"
docker run --rm \
  -v "${FIXTURE_DIR}/Caddyfile.smoke:/tmp/Caddyfile:ro" \
  "$IMAGE" caddy adapt --config /tmp/Caddyfile --adapter caddyfile >/dev/null
echo "ok: Caddyfile adapts"

echo
echo "all checks passed"
