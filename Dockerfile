#1 instal/compil des deps
FROM node:24-slim AS deps

RUN apt-get update \
  && apt-get install -y --no-install-recommends python3 make g++ \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

#2 image
FROM node:24-slim AS runtime
# Correctifs de sécurité de la base (paquets OS) au moment du build
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get -y upgrade && rm -rf /var/lib/apt/lists/*
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack /root/.npm  # npm/corepack inutiles à l'exécution (tar, cross-spawn... embarqués vulnérables)

WORKDIR /app
ENV NODE_ENV=production

COPY --from=deps /app/node_modules ./node_modules
COPY package.json ./
COPY src ./src

RUN mkdir -p data && chown node:node data
USER node

EXPOSE 3000
CMD ["node", "src/server.js"]
