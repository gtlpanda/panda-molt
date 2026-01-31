FROM node:22-slim

LABEL maintainer="user@example.com"
LABEL description="Lightweight OpenClaw AI assistant for 24/7 operation"

# Install minimal dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        curl \
        ca-certificates \
        docker.io \
    && rm -rf /var/lib/apt/lists/*

# Create directory structure
RUN mkdir -p /home/node/.openclaw/workspace && \
    mkdir -p /home/node/.npm && \
    chown -R node:node /home/node

# Install OpenClaw as node user
USER node
WORKDIR /home/node
RUN npm install -g openclaw@latest --omit=dev

# Add node user to docker group
USER root
RUN usermod -aG docker node

# Switch back to node user
USER node

# Expose gateway ports
EXPOSE 18789 18790

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:18789/health || exit 1

WORKDIR /home/node/.openclaw

# Run gateway
CMD ["openclaw", "gateway", "--port", "18789", "--verbose"]
