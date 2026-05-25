# syntax=docker/dockerfile:1

# Build a custom Caddy binary with the Cloudflare DNS plugin compiled in, so
# Caddy can solve ACME DNS-01 challenges (no inbound :80/:443 challenge port).
# xcaddy via the official `caddy:*-builder` image is the Caddy-sanctioned build
# path. Both the Caddy version and the plugin version are pinned for
# reproducibility — this image terminates public-facing TLS and holds the
# operator's Cloudflare DNS token, so the build inputs are security-relevant.

ARG CADDY_VERSION=2.11.3
ARG CLOUDFLARE_PLUGIN_VERSION=v0.2.4

FROM caddy:${CADDY_VERSION}-builder AS builder

# Re-declare inside the stage so the RUN below can see it (ARGs before the
# first FROM are only visible to FROM lines unless re-declared).
ARG CLOUDFLARE_PLUGIN_VERSION
RUN xcaddy build \
      --with github.com/caddy-dns/cloudflare@${CLOUDFLARE_PLUGIN_VERSION}

FROM caddy:${CADDY_VERSION}

# Swap in the plugin-enabled binary; keep the upstream image's ENTRYPOINT/CMD
# (`caddy run --config /etc/caddy/Caddyfile --adapter caddyfile`) so consumers
# mount their Caddyfile at the conventional path and a `/data` volume for certs.
COPY --from=builder /usr/bin/caddy /usr/bin/caddy

LABEL org.opencontainers.image.source="https://github.com/basedinfra/caddy"
LABEL org.opencontainers.image.description="Caddy with the caddy-dns/cloudflare plugin for DNS-01 ACME (BaseInfra public-door TLS termination)"
LABEL org.opencontainers.image.licenses="Apache-2.0"
