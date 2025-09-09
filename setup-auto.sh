#!/bin/bash

# Auto-detect container runtime and run setup
echo "🔍 Detecting container runtime..."

if command -v podman &> /dev/null; then
    echo "✅ Podman detected - using Podman setup"
    if [ -f "./setup-podman.sh" ]; then
        ./setup-podman.sh
    else
        echo "❌ setup-podman.sh not found"
        exit 1
    fi
elif command -v docker &> /dev/null; then
    echo "✅ Docker detected - using Docker setup"
    if [ -f "./setup.sh" ]; then
        ./setup.sh
    else
        echo "❌ setup.sh not found"
        exit 1
    fi
else
    echo "❌ Neither Docker nor Podman found!"
    echo "Please install either Docker or Podman and try again."
    echo ""
    echo "To install Podman:"
    echo "  macOS: brew install podman"
    echo "  Linux: Check your distribution's package manager"
    echo ""
    echo "To install Docker:"
    echo "  Visit: https://docs.docker.com/get-docker/"
    exit 1
fi
