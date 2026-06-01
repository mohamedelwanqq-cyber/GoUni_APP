FROM node:22-alpine AS base

WORKDIR /app

COPY package.json tsconfig.json next.config.mjs ./
COPY app ./app

RUN npm install -g pnpm && pnpm install --prod=false && pnpm run build

FROM node:22-alpine AS runtime
WORKDIR /app

COPY --from=base /app/package.json ./
COPY --from=base /app/node_modules ./node_modules
COPY --from=base /app/.next ./.next
COPY --from=base /app/next.config.mjs ./next.config.mjs

ENV NODE_ENV=production
ENV PORT=3000

EXPOSE 3000

CMD ["pnpm", "start"]

