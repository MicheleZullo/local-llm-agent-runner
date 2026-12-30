FROM node:22-slim

# Install minimal runtime tools for agent workflows without leaving apt caches
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    ca-certificates \
    python3 \
    && rm -rf /var/lib/apt/lists/*

# Pre-install OpenCode so containers can run without runtime internet access
RUN npm install -g opencode-ai

WORKDIR /workspace

ENTRYPOINT ["opencode"]
