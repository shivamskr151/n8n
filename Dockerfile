# Use specific version tag for production stability
FROM n8nio/n8n:latest

# Set working directory
WORKDIR /home/node

# Create necessary directories with proper permissions
RUN mkdir -p /home/node/.n8n && \
    chown -R node:node /home/node/.n8n && \
    chmod 700 /home/node/.n8n

# Switch to node user (non-root for security)
USER node

# Expose n8n port
EXPOSE 5678

# Add healthcheck
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD node -e "require('http').get('http://localhost:5678/healthz', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

# Start n8n - the base image entrypoint handles the 'n8n' command
# We just need to pass 'start' as the argument
CMD ["start"]

