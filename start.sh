#!/bin/bash

# Function to check if a service is reachable
check_service() {
    local host=$1
    local port=$2
    local service_name=$3
    local max_attempts=30
    local attempt=1

    echo "Waiting for $service_name to be ready..."
    while [ $attempt -le $max_attempts ]; do
        if curl -f --connect-timeout 5 http://$host:$port/api/tags > /dev/null 2>&1; then
            echo "✅ $service_name is ready!"
            return 0
        fi
        echo "⏳ Attempt $attempt/$max_attempts: $service_name not ready yet..."
        sleep 10
        attempt=$((attempt + 1))
    done
    
    echo "❌ $service_name failed to become ready after $((max_attempts * 10)) seconds"
    return 1
}

# Wait for Ollama service to be ready
if check_service "ollama" "11434" "Ollama"; then
    # Pull the required model
    echo "📥 Pulling llama3.2:1b model..."
    if curl -X POST http://ollama:11434/api/pull -d '{"name": "llama3.2:1b"}' --connect-timeout 30; then
        echo "✅ Model download completed!"
    else
        echo "⚠️  Model download failed, but continuing..."
    fi
else
    echo "⚠️  Ollama service not ready, but starting app anyway..."
fi

# Start the Streamlit application
echo "🚀 Starting RAG Chatbot application..."
exec streamlit run app.py --server.port=8501 --server.address=0.0.0.0
