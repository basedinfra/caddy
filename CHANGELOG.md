# Changelog

All notable changes to the BaseInfra `caddy` image are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html)
for the major tag (`:v1`, `:v2`). Immutable date-stamped tags (`:v1.YYYYMMDD`)
are produced by the weekly rebuild.

## [v1.0.0] — 2026-05-25

Initial release.

### Added

- Base image: `caddy:2.11.3`.
- `caddy-dns/cloudflare` plugin `v0.2.4`, compiled in via `xcaddy` for ACME
  DNS-01 challenge solving (no inbound `:80`/`:443` challenge port required).
- Multi-arch builds: `linux/amd64` and `linux/arm64`.
- Provenance + SBOM attestations published to GHCR.
- Weekly rebuild workflow refreshing the `:v1` tag with current upstream Caddy
  + security patches.
- Smoke test asserting the `dns.providers.cloudflare` module is present and a
  representative Caddyfile (`dns cloudflare` + `reverse_proxy`) adapts cleanly.
