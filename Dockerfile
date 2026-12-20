# 使用 node:22-slim (Debian + glibc) 而不是 alpine (musl)。
# TypeScript 7.x 的平台二进制包 (@typescript/typescript-linux-x64) 是针对 glibc 编译的，
# 在 musl 环境下会报 "Unable to resolve" 错误。
FROM node:22-slim AS builder

WORKDIR /app

COPY package.json package-lock.json ./
# --no-audit --no-fund 减少构建噪音；默认已包含 optional deps
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

FROM node:22-slim AS runtime

WORKDIR /app

COPY --from=builder /app/dist ./dist
COPY server.mjs ./server.mjs

ENV NODE_ENV=production PORT=80
EXPOSE 80

CMD ["node", "server.mjs"]
