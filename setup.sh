#!/bin/bash

echo "Setting up RAG Chatbot with Docker..."

# Build and start services
echo "Building and starting services..."
docker-compose up -d --build

# Wait for services to be ready
echo "Waiting for services to be ready..."
sleep 30

# Check if we need to ingest data
if [ -f "data/python_guide.txt" ]; then
    echo "Ingesting data..."
    docker-compose exec rag-chatbot python ingest.py
else
    echo "No data file found. You can add documents to the data/ folder and run:"
    echo "docker-compose exec rag-chatbot python ingest.py"
fi

echo "Setup complete! Your RAG Chatbot is available at:"
echo "http://localhost:8501"
echo ""
echo "Ollama API is available at:"
echo "http://localhost:11434"
echo ""
echo "To stop the services, run:"
echo "docker-compose down"
