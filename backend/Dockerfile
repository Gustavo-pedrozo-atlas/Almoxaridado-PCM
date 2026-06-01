# Build stage
FROM node:20-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production && npm cache clean --force

# Copy application files
COPY . .

# Build the application
RUN npm run build

# Production stage
FROM node:20-alpine AS production

WORKDIR /app

# Install production dependencies only
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

# Copy built application from builder stage
COPY --from=builder /app/build ./build
COPY --from=builder /app/ace ./ace
COPY --from=builder /app/adonisrc.ts ./adonisrc.ts
COPY --from=builder /app/config ./config
COPY --from=builder /app/start ./start
COPY --from=builder /app/.env ./

# Create directories for uploads, logs, and backups
RUN mkdir -p uploads logs backups && chown -R node:node /app

# Switch to non-root user
USER node

# Expose port
EXPOSE 3333

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD node ace healthcheck || exit 1

# Start the application
CMD ["node", "bin/server.js"]