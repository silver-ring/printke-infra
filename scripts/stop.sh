#!/bin/bash
# PrintKe Infrastructure - Stop Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "======================================"
echo "Stopping PrintKe Infrastructure"
echo "======================================"

cd "$PROJECT_DIR"

# Stop services
echo ""
echo "Stopping services..."
docker compose down

echo ""
echo "======================================"
echo "All services stopped successfully!"
echo "======================================"
echo ""
echo "To start services again, run: ./scripts/start.sh"
echo "To remove volumes, run: docker compose down -v"
echo "======================================"
