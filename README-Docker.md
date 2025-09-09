# Docker Setup for RAG Chatbot

This repository contains a dockerized RAG (Retrieval-Augmented Generation) chatbot application.

## Services

The application consists of three main services:

1. **PostgreSQL Database** (`postgres`) - Vector database with pgvector extension
2. **Ollama LLM Service** (`ollama`) - Local LLM inference server
3. **RAG Chatbot Application** (`rag-chatbot`) - Streamlit web interface

## Quick Start

### Prerequisites

- Docker and Docker Compose installed
- At least 8GB of RAM (for running Llama 3.1:8b model)
- About 10GB of free disk space

### Setup and Run

1. **Clone and navigate to the repository:**
   ```bash
   cd /path/to/rag_chatbot
   ```

2. **Run the automated setup:**
   ```bash
   ./setup.sh
   ```

   Or manually:
   ```bash
   # Build and start all services
   docker-compose up -d --build
   
   # Wait for services to initialize (especially Ollama model download)
   # This may take 10-15 minutes on first run
   
   # Ingest your data (optional)
   docker-compose exec rag-chatbot python ingest.py
   ```

3. **Access the application:**
   - RAG Chatbot Web Interface: http://localhost:8501
   - Ollama API: http://localhost:11434

## Usage

### Adding Documents

1. Place your documents in the `data/` folder
2. Run the ingestion script:
   ```bash
   docker-compose exec rag-chatbot python ingest.py
   ```

### Managing Services

```bash
# View logs
docker-compose logs -f rag-chatbot
docker-compose logs -f ollama

# Stop services
docker-compose down

# Stop and remove volumes (clears database)
docker-compose down -v

# Rebuild specific service
docker-compose up -d --build rag-chatbot
```

### Development

To make changes to the application:

1. Edit the source files
2. Rebuild the container:
   ```bash
   docker-compose up -d --build rag-chatbot
   ```

## Environment Variables

Key environment variables (configured in docker-compose.yml):

- `DATABASE_URL`: PostgreSQL connection string
- `COLLECTION`: Database table name for documents
- `EMBEDDING_MODEL`: Sentence transformer model name
- `OLLAMA_BASE_URL`: Ollama service URL

## Volumes

- `postgres_data`: PostgreSQL database files
- `ollama_data`: Ollama models and cache
- `./data`: Document data directory (mounted to container)

## Troubleshooting

### Common Issues

1. **Services not starting:**
   ```bash
   docker-compose logs
   ```

2. **Ollama model not downloading:**
   ```bash
   # Check Ollama logs
   docker-compose logs ollama
   
   # Manually pull model
   docker-compose exec ollama ollama pull llama3.1:8b
   ```

3. **Database connection issues:**
   ```bash
   # Check if PostgreSQL is ready
   docker-compose exec postgres pg_isready -U rag_user -d rag_chatbot
   ```

4. **Out of memory:**
   - Increase Docker memory allocation to at least 8GB
   - Use a smaller model like `llama3.1:1b` by modifying `app.py`

### Performance Tips

- Use SSD storage for better I/O performance
- Allocate more memory to Docker if available
- Consider using GPU acceleration for Ollama (requires nvidia-docker)

## Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Streamlit     │    │   PostgreSQL    │    │     Ollama      │
│   (Port 8501)   │◄──►│   + pgvector    │    │   (Port 11434)  │
│                 │    │   (Port 5432)   │    │                 │
│  RAG Chatbot    │    │                 │    │   LLM Service   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

The application flow:
1. User submits query via Streamlit interface
2. Query is embedded and searched against PostgreSQL vector database
3. Retrieved context is sent to Ollama LLM for response generation
4. Generated response is displayed to user with source references
