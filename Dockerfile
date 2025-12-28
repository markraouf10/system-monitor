FROM ubuntu:22.04

# Prevent interactive prompts during install
ENV DEBIAN_FRONTEND=noninteractive

# Install required system tools (NO GUI tools)
RUN apt update && apt install -y \
    procps \
    bc \
    iproute2 \
    net-tools \
    coreutils \
    nano \
    && rm -rf /var/lib/apt/lists/*

# Set working directory inside container
WORKDIR /app

# Copy monitoring script into container
COPY monitor.sh .

# Make script executable
RUN chmod +x monitor.sh

# Run monitoring script
CMD ["./monitor.sh"]
