# caddy (BaseInfra)

A pre-built [Caddy](https://caddyserver.com) image with the
[`caddy-dns/cloudflare`](https://github.com/caddy-dns/cloudflare) plugin
compiled in, so Caddy can obtain publicly-trusted Let's Encrypt certificates via
**ACME DNS-01** — no inbound `:80`/`:443` challenge port required.

BaseInfra uses it as a sidecar accessory that terminates public TLS on `:8443`
and reverse-proxies to an internal-only Headscale coordination server, opening a
public "door" for BYO agents to join the tailnet without exposing Headscale
directly or colliding with kamal-proxy's `:443`.

```dockerfile
FROM ghcr.io/basedinfra/caddy:v1
```

## Image

- **Registry**: [`ghcr.io/basedinfra/caddy`](https://github.com/basedinfra/caddy/pkgs/container/caddy)
- **Architectures**: `linux/amd64`, `linux/arm64`
- **License**: Apache-2.0 (upstream Caddy + plugin); MIT for this repo's packaging
- **Attestations**: provenance + SBOM (viewable on the GHCR package page)

## What's inside

| Component | Source | Pin |
|-----------|--------|-----|
| Caddy | `caddy:2.11.3` (upstream) | `2.11.3` |
| `caddy-dns/cloudflare` | `xcaddy --with` at build time | `v0.2.4` |

Both pins live as `ARG`s in the `Dockerfile`. The image keeps Caddy's upstream
`ENTRYPOINT`/`CMD` (`caddy run --config /etc/caddy/Caddyfile --adapter
caddyfile`), so consumers mount their Caddyfile at `/etc/caddy/Caddyfile` and a
`/data` volume for certificate persistence.

## Why a custom image (and why owned)

Caddy's stock image does not include any DNS provider plugins. The Cloudflare
plugin must be compiled in via [`xcaddy`](https://github.com/caddyserver/xcaddy).
Because this container **holds the operator's Cloudflare DNS token and
terminates public-facing TLS**, BaseInfra owns and digest-pins the image (rather
than trusting a community build) for supply-chain control. Digest-pinning a
security component negates a community image's auto-update advantage anyway, so
owning costs roughly the same maintenance while adding control — matching the
`node-kamal-base` / `smee-client` precedent.

## Usage

The intended deployment is as a Kamal accessory. A representative Caddyfile
(synced to the host, mounted read-only):

```caddyfile
{
	admin off
}

headscale.app.example.com:8443 {
	tls {
		dns cloudflare {env.CLOUDFLARE_API_TOKEN}
	}
	# Deny Headscale's admin REST API + metrics at the public door.
	@admin path /api/v1/* /metrics
	respond @admin 404
	reverse_proxy baseinfra-headscale:8080 {
		flush_interval -1
	}
}
```

`CLOUDFLARE_API_TOKEN` should be a **least-privilege, single-zone, DNS-edit-only**
token (not the operator's shared Cloudflare token) — it is recoverable from the
running container via `docker inspect`/`exec`, so a Caddy compromise should not
hand over broader Cloudflare access. `admin off` removes Caddy's `:2019` admin
endpoint, which would otherwise expose the resolved config (including the token).

The Let's Encrypt **private key** lives in the `/data` host volume — keep that
path `0600`, its parent dir non-world-readable, and exclude it from unencrypted
backups.

## Tag scheme

| Tag | Stability | Use when |
|-----|-----------|----------|
| `:v1` | Moving — refreshed weekly by the rebuild workflow | You want rolling security patches |
| `:v1.YYYYMMDD` | Immutable — date-stamped at publish time | You want a reproducible build pinned to a specific week |
| `:v1.0.0` (SemVer) | Immutable — matches the git tag | You want a reproducible build pinned to a release |
| `@sha256:…` | Immutable digest — strongest pin | Production (BaseInfra pins by digest) |

Find the current digest:

```bash
docker buildx imagetools inspect ghcr.io/basedinfra/caddy:v1
```

## Versioning policy

- **Moving `:v1`** — rebuilt weekly (Mondays 08:00 UTC) to pull in upstream
  `caddy:2.11.3` refreshes and base-image security patches.
- **`:v1.YYYYMMDD`** — immutable, produced on every tag push and weekly rebuild.
- **`:v1.X.Y`** (git tag) — immutable, produced on tag push.
- **Major bump `:v2`** — only when Caddy's major version changes or a
  BC-breaking change lands. `:v1` stays alive ≥90 days after `:v2` ships.

## Bumping Caddy or the plugin

1. Edit `ARG CADDY_VERSION` and/or `ARG CLOUDFLARE_PLUGIN_VERSION` in `Dockerfile`.
2. Update `CHANGELOG.md` under a new version header.
3. Commit + push to `main`.
4. Tag: `git tag v1.x.y && git push --tags`.
5. `publish.yml` builds, smoke-tests, and pushes multi-arch with provenance + SBOM.

## Local validation

```bash
docker buildx build --platform linux/amd64 --load -t caddy-cloudflare:dev .
bash test/smoke.sh caddy-cloudflare:dev
```

The smoke test asserts the binary runs, the `dns.providers.cloudflare` module is
present, and a Caddyfile using `dns cloudflare` adapts cleanly.

## Reporting issues

File issues at <https://github.com/basedinfra/caddy/issues>.
