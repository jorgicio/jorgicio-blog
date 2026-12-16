# Dockerfile
# -------------------------------------------------
# 1️⃣  Build stage – install deps & copy source
# -------------------------------------------------
FROM node:26-alpine AS base

# pnpm is not bundled in Node 26 Alpine; install it via apk
RUN apk add --no-cache pnpm

WORKDIR /app

# Copy package.json and pnpm-lock.yaml first (leverages Docker layer caching)
COPY package.json pnpm-lock.yaml ./
COPY pnpm-workspace.yaml ./

# Approve all build scripts so pnpm install can proceed
RUN CI=true pnpm approve-builds --all --yes

# Run clear cache
RUN CI=true pnpm cache prune

# Run clear packages not being used
RUN CI=true pnpm store prune

# Install dependencies (no lockfile changes needed since we approved builds)
RUN CI=true pnpm install --no-frozen-lockfile

# Copy the whole source tree (includes node_modules after the install)
COPY . .

# Set environment variables that Strapi reads
ENV NODE_ENV=development
ENV DATABASE_CLIENT=postgres
ENV DATABASE_HOST=db
ENV DATABASE_PORT=5432
ENV DATABASE_NAME=strapi
ENV DATABASE_USERNAME=strapi
ENV DATABASE_PASSWORD=strapi
ENV NODE_OPTIONS="--max-old-space-size=4096"

RUN pnpm build

# Run the development server (watch mode) — pnpm adds node_modules/.bin to PATH
CMD ["pnpm", "develop"]
