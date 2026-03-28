#!/bin/sh
set -e

# ── Custom certificates ──────────────────────────────────────────────────────
if [ -d /opt/custom-certificates ]; then
  echo "Trusting custom certificates from /opt/custom-certificates."
  export NODE_OPTIONS="--use-openssl-ca ${NODE_OPTIONS:-}"
  export SSL_CERT_DIR=/opt/custom-certificates
  c_rehash /opt/custom-certificates
fi

# ── Ensure storage directory structure ────────────────────────────────────────
mkdir -p /storage/.n8n

# ── Start n8n on port 80 (Once convention) ────────────────────────────────────
# N8N_PORT is set in the Dockerfile; can be overridden via env if needed.
exec n8n start
