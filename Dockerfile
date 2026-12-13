# HOUSE NEAR ME — single-service Docker image
# Builds the pnpm monorepo (API + frontend), then runs the Express API which
# also serves the built frontend on the same origin.

FROM node:24-slim

# Install pnpm (more reliable than corepack across Node images)
RUN npm install -g pnpm@10

WORKDIR /app

COPY . .

# Install all workspace deps from the lockfile
RUN pnpm install --frozen-lockfile

# Build the frontend (needs PORT + BASE_PATH) and the API bundle.
# We scope PORT/BASE_PATH to this RUN so they don't clash with Render's runtime PORT.
RUN PORT=5173 BASE_PATH=/ pnpm -r --if-present run build

# API serves the built frontend from here
ENV STATIC_DIR=/app/artifacts/nearme/dist/public
ENV NODE_ENV=production

# Render injects $PORT; the API listens on it. EXPOSE is documentation only.
EXPOSE 8080

CMD ["node", "artifacts/api-server/dist/index.mjs"]
