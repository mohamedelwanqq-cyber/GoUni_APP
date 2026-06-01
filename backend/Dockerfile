FROM node:22-alpine AS base

WORKDIR /app

COPY package.json tsconfig.json ./
COPY src ./src

RUN npm install -g pnpm && pnpm install --prod=false && pnpm run build

FROM node:22-alpine AS runtime
WORKDIR /app

COPY --from=base /app/package.json ./
COPY --from=base /app/node_modules ./node_modules
COPY --from=base /app/dist ./dist

ENV NODE_ENV=production
ENV PORT=4000

EXPOSE 4000

CMD ["node", "dist/server.js"]

