# syntax=docker/dockerfile:1

ARG NODE_VERSION=24.13.1
ARG N8N_VERSION=latest

# ---------------------------------------------------------------------------
# Stage 1: Install n8n and rebuild native addons for the target platform
# ---------------------------------------------------------------------------
FROM node:${NODE_VERSION}-alpine AS builder

ARG N8N_VERSION

RUN apk add --no-cache python3 make g++

RUN --mount=type=cache,target=/root/.npm \
    npm install -g n8n@${N8N_VERSION} \
    && npm rebuild sqlite3 isolated-vm -g

# ---------------------------------------------------------------------------
# Stage 2: Minimal production image adapted for Once
# ---------------------------------------------------------------------------
FROM node:${NODE_VERSION}-alpine

RUN apk add --no-cache \
      tini \
      curl \
      openssl \
      sqlite \
    && addgroup -g 1000 -S node 2>/dev/null || true \
    && adduser  -u 1000 -S node -G node 2>/dev/null || true

# Copy n8n from builder and create proper symlink for bin
COPY --from=builder /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -sf /usr/local/lib/node_modules/n8n/bin/n8n /usr/local/bin/n8n

# Once convention: persistent data lives in /storage
RUN mkdir -p /storage /hooks \
    && chown -R node:node /storage

# Symlink n8n data dir → /storage so Once backups capture everything
RUN mkdir -p /home/node \
    && ln -s /storage /home/node/.n8n \
    && chown -R node:node /home/node

# Copy entrypoint and hooks
COPY docker-entrypoint.sh /docker-entrypoint.sh
COPY hooks/ /hooks/
RUN chmod +x /docker-entrypoint.sh /hooks/*

ENV NODE_ENV=production
ENV N8N_PORT=80
ENV N8N_USER_FOLDER=/storage
ENV N8N_ENDPOINT_HEALTH=/up
ENV SHELL=/bin/sh

# Once convention: serve on port 80
EXPOSE 80

USER node
WORKDIR /home/node

ENTRYPOINT ["tini", "--"]
CMD ["/docker-entrypoint.sh"]

LABEL org.opencontainers.image.title="once-n8n" \
      org.opencontainers.image.description="n8n workflow automation, packaged for Once" \
      org.opencontainers.image.source="https://github.com/sroberts/once-n8n"
