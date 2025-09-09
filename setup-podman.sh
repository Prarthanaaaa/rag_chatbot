#!/bin/bash

echo "Setting up RAG Chatbot with Podman..."

# Check if podman-compose is available, fallback to podman compose
if command -v podman-compose &> /dev/null; then
    COMPOSE_CMD="podman-compose"
    COMPOSE_FILE="podman-compose.yml"
elif podman compose --help &> /dev/null; then
    COMPOSE_CMD="podman compose"
    COMPOSE_FILE="podman-compose.yml"
else
    echo "Error: Neither podman-compose nor 'podman compose' is available."
    echo "Please install podman-compose or use a newer version of Podman."
    exit 1
fi

echo "Using: $COMPOSE_CMD"

# Build and start services
echo "Building and starting services..."
$COMPOSE_CMD -f $COMPOSE_FILE up -d --build

# Wait for services to be ready
echo "Waiting for services to be ready..."
sleep 30

# Check if we need to ingest data
if [ -f "data/python_guide.txt" ]; then
    echo "Ingesting data..."
    $COMPOSE_CMD -f $COMPOSE_FILE exec rag-chatbot python ingest.py
else
    echo "No data file found. You can add documents to the data/ folder and run:"
    echo "$COMPOSE_CMD -f $COMPOSE_FILE exec rag-chatbot python ingest.py"
fi

echo "Setup complete! Your RAG Chatbot is available at:"
echo "http://localhost:8501"
echo ""
echo "Ollama API is available at:"
echo "http://localhost:11434"
echo ""
echo "To stop the services, run:"
echo "$COMPOSE_CMD -f $COMPOSE_FILE down"
