FROM node:22-alpine

RUN apk add --no-cache tini

WORKDIR /app
ENV NODE_ENV=production \
    PORT=80 \
    DATA_DIR=/srv/data

COPY package.json ./
COPY server.js sources.json ./
COPY lib ./lib
COPY public ./public

ARG GIT_SHA=dev
ENV GIT_SHA=${GIT_SHA}

# COPY keeps the host's file modes; a checkout made with a strict umask (e.g. 077) would leave the
# app unreadable for the non-root user. Make it world-readable (dirs traversable), still root-owned.
RUN chmod -R u=rwX,go=rX /app \
 && mkdir -p /srv/data && chown node:node /srv/data
USER node

# Docker lets unprivileged processes bind ports < 1024 inside the container
# (net.ipv4.ip_unprivileged_port_start=0), so the non-root user can listen on 80.
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s \
  CMD wget -qO- http://127.0.0.1:${PORT}/healthz >/dev/null || exit 1

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["node", "server.js"]
