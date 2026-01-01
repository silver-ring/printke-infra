#!/bin/bash
# PrintKe Infrastructure - Start Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "======================================"
echo "Starting PrintKe Infrastructure"
echo "======================================"

cd "$PROJECT_DIR"

# Check if .env file exists
if [ ! -f .env ]; then
    echo "Error: .env file not found!"
    echo "Please copy .env.example to .env and configure it."
    exit 1
fi

# Load environment variables
source .env

# Pull latest images
echo ""
echo "Pulling latest Docker images..."
docker compose pull

# Start services
echo ""
echo "Starting services..."
docker compose up -d

# Wait for services to be healthy
echo ""
echo "Waiting for services to be healthy..."
sleep 5

# Check service status
echo ""
echo "Service Status:"
echo "======================================"
docker compose ps

# Display service URLs
echo ""
echo "======================================"
echo "PrintKe Services are running!"
echo "======================================"
echo ""
echo "Service URLs:"
echo "  - Traefik Dashboard: http://localhost:8080"
echo "  - MinIO Console:     http://localhost:9001"
echo "  - API Health:        http://localhost/api/health"
echo "  - Admin Dashboard:   http://localhost"
echo ""
echo "Database Connections:"
echo "  - PostgreSQL: localhost:5436"
echo "  - Redis:      localhost:6385"
echo ""
echo "To view logs, run: ./scripts/logs.sh"
echo "To stop services, run: ./scripts/stop.sh"
echo "======================================"
