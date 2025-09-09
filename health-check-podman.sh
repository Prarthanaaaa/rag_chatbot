#!/bin/bash

echo "Checking RAG Chatbot Podman setup..."

# Check if Podman is running
if ! podman info > /dev/null 2>&1; then
    echo "❌ Podman is not running or not installed. Please install Podman and try again."
    exit 1
fi

echo "✅ Podman is running"

# Check if podman-compose is available
COMPOSE_CMD=""
if command -v podman-compose &> /dev/null; then
    COMPOSE_CMD="podman-compose"
    echo "✅ podman-compose is available"
elif podman compose --help &> /dev/null; then
    COMPOSE_CMD="podman compose"
    echo "✅ podman compose is available"
else
    echo "❌ Neither podman-compose nor 'podman compose' is available"
    echo "Please install podman-compose: pip install podman-compose"
    echo "Or use a newer version of Podman that includes 'podman compose'"
    exit 1
fi

# Check if services are running
if $COMPOSE_CMD -f podman-compose.yml ps | grep -q "Up\|running"; then
    echo "✅ Some services are running"
    $COMPOSE_CMD -f podman-compose.yml ps
else
    echo "⚠️  No services are currently running"
    echo "Run './setup-podman.sh' or '$COMPOSE_CMD -f podman-compose.yml up -d' to start services"
fi

# Check available disk space
AVAILABLE_SPACE=$(df . | tail -1 | awk '{print $4}')
REQUIRED_SPACE=10000000  # 10GB in KB

if [ "$AVAILABLE_SPACE" -lt "$REQUIRED_SPACE" ]; then
    echo "⚠️  Low disk space. At least 10GB recommended for Ollama models"
else
    echo "✅ Sufficient disk space available"
fi

# Check available memory
if command -v free &> /dev/null; then
    AVAILABLE_MEM=$(free -m | grep '^Mem:' | awk '{print $7}')
    REQUIRED_MEM=6000  # 6GB

    if [ "$AVAILABLE_MEM" -lt "$REQUIRED_MEM" ]; then
        echo "⚠️  Low available memory. At least 6GB recommended for LLM inference"
    else
        echo "✅ Sufficient memory available"
    fi
else
    echo "⚠️  Cannot check memory (free command not available)"
fi

echo ""
echo "Health check complete!"
echo "To start the application: ./setup-podman.sh"
echo "To view logs: $COMPOSE_CMD -f podman-compose.yml logs -f"
echo "To stop services: $COMPOSE_CMD -f podman-compose.yml down"
