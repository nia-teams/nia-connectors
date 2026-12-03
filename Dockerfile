FROM node:20-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY tsconfig.server.json tsconfig.web.json ./
COPY server/src ./server/src
COPY shared ./shared
COPY web ./web
RUN npm run build

FROM node:20-alpine
ENV NODE_ENV=production \
    HOST=0.0.0.0
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force \
    && install -d -m 0700 -o node -g node /home/node/.nia-connectors
COPY --from=build /app/dist ./dist
USER node
EXPOSE 3840
CMD ["node", "dist/server/src/index.js"]
