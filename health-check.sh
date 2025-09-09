#!/bin/bash

echo "Checking RAG Chatbot Docker setup..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

echo "✅ Docker is running"

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo "❌ docker-compose is not installed or not in PATH"
    exit 1
fi

echo "✅ docker-compose is available"

# Check if services are running
if docker-compose ps | grep -q "Up"; then
    echo "✅ Some services are running"
    docker-compose ps
else
    echo "⚠️  No services are currently running"
    echo "Run './setup.sh' or 'docker-compose up -d' to start services"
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
AVAILABLE_MEM=$(free -m | grep '^Mem:' | awk '{print $7}')
REQUIRED_MEM=6000  # 6GB

if [ "$AVAILABLE_MEM" -lt "$REQUIRED_MEM" ]; then
    echo "⚠️  Low available memory. At least 6GB recommended for LLM inference"
else
    echo "✅ Sufficient memory available"
fi

echo ""
echo "Health check complete!"
echo "To start the application: ./setup.sh"
echo "To view logs: docker-compose logs -f"
echo "To stop services: docker-compose down"
