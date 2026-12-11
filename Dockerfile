
# Use lightweight Debian base image
FROM debian:bookworm-slim

# Install application dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    fortune-mod \
    fortunes-min \
    cowsay \
    netcat-openbsd \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Add game utilities to PATH
ENV PATH="/usr/games:${PATH}"

# Create a non-root application user
RUN groupadd --system wisecow && \
    useradd --system \
    --gid wisecow \
    --home-dir /app \
    --shell /usr/sbin/nologin \
    wisecow && \
    mkdir -p /app && \
    chown -R wisecow:wisecow /app

# Set working directory
WORKDIR /app

# Copy application source
COPY --chown=wisecow:wisecow --chmod=0755 wisecow.sh .

# Expose application port
EXPOSE 4499

# Run application as non-root
USER wisecow

# Start Wisecow
CMD ["./wisecow.sh"]

