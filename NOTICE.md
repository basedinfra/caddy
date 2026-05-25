# Notices

This repository's packaging code (Dockerfile, workflows, scripts) is licensed
under the MIT License. See `LICENSE`.

The published image bundles the following upstream software, each under its own
license:

## Caddy

- Project: `caddy`
- Upstream: https://github.com/caddyserver/caddy
- Base image: `caddy:2.11.3` (and `caddy:2.11.3-builder` at build time)
- License: Apache License 2.0

## caddy-dns/cloudflare

- Project: `caddy-dns/cloudflare` (Cloudflare DNS provider plugin for Caddy)
- Upstream: https://github.com/caddy-dns/cloudflare
- Version: `v0.2.4` (compiled in via `xcaddy --with`)
- License: Apache License 2.0

The full Apache License 2.0 text is available at
<https://www.apache.org/licenses/LICENSE-2.0>.
