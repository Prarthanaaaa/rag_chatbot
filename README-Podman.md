# Podman Setup for RAG Chatbot

This repository contains a Podman-compatible RAG (Retrieval-Augmented Generation) chatbot application.

## Services

The application consists of three main services:

1. **PostgreSQL Database** (`postgres`) - Vector database with pgvector extension
2. **Ollama LLM Service** (`ollama`) - Local LLM inference server
3. **RAG Chatbot Application** (`rag-chatbot`) - Streamlit web interface

## Prerequisites

- **Podman** installed and running
- **podman-compose** or Podman with compose support
- At least 8GB of RAM (for running Llama 3.1:8b model)
- About 10GB of free disk space

### Installing Podman Compose

If you don't have podman-compose:

```bash
# Option 1: Install podman-compose
pip install podman-compose

# Option 2: Use built-in compose (Podman 4.0+)
# No additional installation needed
```

## Quick Start

### Setup and Run

1. **Check system requirements:**
   ```bash
   ./health-check-podman.sh
   ```

2. **Run the automated setup:**
   ```bash
   ./setup-podman.sh
   ```

   Or manually:
   ```bash
   # Using podman-compose
   podman-compose -f podman-compose.yml up -d --build
   
   # OR using podman compose
   podman compose -f podman-compose.yml up -d --build
   
   # Wait for services to initialize (especially Ollama model download)
   # This may take 10-15 minutes on first run
   
   # Ingest your data (optional)
   podman-compose -f podman-compose.yml exec rag-chatbot python ingest.py
   ```

3. **Access the application:**
   - RAG Chatbot Web Interface: http://localhost:8501
   - Ollama API: http://localhost:11434

## Podman-Specific Features

### SELinux Compatibility
- Volume mounts include `:Z` flag for SELinux context
- Proper file permissions for rootless containers

### Rootless Operation
- Runs without root privileges by default
- Uses user namespaces for security

### systemd Integration
You can run as a systemd service:

```bash
# Generate systemd unit files
podman generate systemd --new --name rag_postgres > ~/.config/systemd/user/rag-postgres.service
podman generate systemd --new --name rag_ollama > ~/.config/systemd/user/rag-ollama.service
podman generate systemd --new --name rag_chatbot_app > ~/.config/systemd/user/rag-chatbot.service

# Enable and start services
systemctl --user daemon-reload
systemctl --user enable --now rag-postgres rag-ollama rag-chatbot
```

## Usage

### Adding Documents

1. Place your documents in the `data/` folder
2. Run the ingestion script:
   ```bash
   podman-compose -f podman-compose.yml exec rag-chatbot python ingest.py
   ```

### Managing Services

```bash
# View logs
podman-compose -f podman-compose.yml logs -f rag-chatbot
podman-compose -f podman-compose.yml logs -f ollama

# Stop services
podman-compose -f podman-compose.yml down

# Stop and remove volumes (clears database)
podman-compose -f podman-compose.yml down -v

# Rebuild specific service
podman-compose -f podman-compose.yml up -d --build rag-chatbot
```

### Development

To make changes to the application:

1. Edit the source files
2. Rebuild the container:
   ```bash
   podman-compose -f podman-compose.yml up -d --build rag-chatbot
   ```

## Podman vs Docker Differences

### Volume Handling
- Uses `:Z` flag for SELinux relabeling
- Rootless containers may have different UID/GID mapping

### Networking
- Podman uses CNI networking by default
- Container-to-container communication works the same

### Health Checks
- Simplified dependency management (removed Docker health check conditions)

## Troubleshooting

### Common Podman Issues

1. **Permission denied errors:**
   ```bash
   # Check SELinux context
   ls -lZ data/
   
   # Fix permissions
   podman unshare chown -R 1000:1000 data/
   ```

2. **Services not communicating:**
   ```bash
   # Check network
   podman network ls
   podman network inspect podman_default
   ```

3. **Ollama model not downloading:**
   ```bash
   # Check Ollama logs
   podman-compose -f podman-compose.yml logs ollama
   
   # Manually pull model
   podman-compose -f podman-compose.yml exec ollama ollama pull llama3.1:8b
   ```

4. **Database connection issues:**
   ```bash
   # Check if PostgreSQL is ready
   podman-compose -f podman-compose.yml exec postgres pg_isready -U rag_user -d rag_chatbot
   ```

5. **Port binding issues (rootless):**
   ```bash
   # For ports < 1024, you may need to adjust
   echo 'net.ipv4.ip_unprivileged_port_start=80' | sudo tee /etc/sysctl.d/99-podman.conf
   sudo sysctl --system
   ```

### Performance Tips

- Use SSD storage for better I/O performance
- Consider enabling cgroups v2 for better resource management
- Use `--memory` and `--cpus` flags to limit resource usage

## Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Streamlit     │    │   PostgreSQL    │    │     Ollama      │
│   (Port 8501)   │◄──►│   + pgvector    │    │   (Port 11434)  │
│                 │    │   (Port 5432)   │    │                 │
│  RAG Chatbot    │    │                 │    │   LLM Service   │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## Security Benefits with Podman

- **Rootless by default** - Enhanced security
- **No daemon** - Direct process management
- **SELinux integration** - Better isolation
- **User namespaces** - UID/GID mapping for security
