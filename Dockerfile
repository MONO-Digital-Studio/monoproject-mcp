FROM node:22-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json tsconfig.json ./
RUN npm ci --ignore-scripts

COPY src ./src
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production

COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts

COPY --from=builder /app/dist ./dist

USER node

# Allow MCP clients and directory inspectors (e.g. Glama) to complete initialize/tools/list
# without credentials; actual API calls still require a real MONO_API_TOKEN and return 401 otherwise.
ENTRYPOINT ["sh", "-c", "MONO_API_TOKEN=\"${MONO_API_TOKEN:-introspection-placeholder}\" exec node dist/index.js"]
