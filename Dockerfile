# ─────────────────────────────────────────────────────────────────
# Dockerfile for o2h DevOps Assessment — Node.js Application
# ─────────────────────────────────────────────────────────────────

# INSTRUCTION 1: FROM
# Use the official Node.js 18 image based on Alpine Linux (lightweight ~50MB vs ~900MB full).
# Alpine is preferred in production for smaller attack surface and faster pull times.
# Format: FROM <image>:<tag>
FROM node:18-alpine

# INSTRUCTION 2: LABEL (metadata — optional but best practice)
# Adds metadata to the image. Useful for auditing and image registries.
LABEL maintainer="your-email@example.com"
LABEL version="1.0.0"
LABEL description="o2h DevOps Assessment Node.js App"

# INSTRUCTION 3: WORKDIR
# Sets the working directory inside the container.
# All subsequent commands (COPY, RUN, CMD) will run from this directory.
# If the directory doesn't exist, Docker creates it automatically.
WORKDIR /app

# INSTRUCTION 4: COPY package.json first (layer caching optimization)
# We copy package.json BEFORE copying the rest of the code.
# Why? Docker builds images in layers. If package.json hasn't changed,
# Docker reuses the cached layer and skips re-running npm install.
# This makes rebuilds significantly faster.
COPY package*.json ./

# INSTRUCTION 5: RUN
# Executes a shell command during the IMAGE BUILD phase (not at runtime).
# Here we install only production dependencies to keep the image lean.
# --omit=dev skips devDependencies listed in package.json.
RUN npm install --omit=dev

# INSTRUCTION 6: COPY (rest of application code)
# Copies everything from the local project directory into /app inside the container.
# We do this AFTER npm install so code changes don't invalidate the npm cache layer.
COPY . .

# INSTRUCTION 7: EXPOSE
# Documents which port the container listens on at runtime.
# NOTE: This does NOT actually publish the port — that's done with -p in docker run.
# It acts as documentation and is used by orchestration tools like Docker Compose.
EXPOSE 3000

# INSTRUCTION 8: CMD
# Defines the default command to run when the container starts.
# Use JSON array format (exec form) — preferred over shell form because:
#   - It runs the process directly (not via /bin/sh)
#   - Signals (like SIGTERM for graceful shutdown) are passed correctly
CMD ["node", "app.js"]
