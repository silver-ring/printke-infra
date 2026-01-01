#!/bin/bash
# PrintKe Infrastructure - Logs Script

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

# Display usage
if [ "$1" == "--help" ] || [ "$1" == "-h" ]; then
    echo "Usage: ./scripts/logs.sh [service] [options]"
    echo ""
    echo "Services:"
    echo "  traefik       - Traefik reverse proxy"
    echo "  postgres      - PostgreSQL database"
    echo "  redis         - Redis cache"
    echo "  minio         - MinIO object storage"
    echo "  printke-api   - PrintKe API backend"
    echo "  printke-admin - PrintKe Admin frontend"
    echo ""
    echo "Options:"
    echo "  -f, --follow  - Follow log output"
    echo "  --tail N      - Show last N lines (default: 100)"
    echo ""
    echo "Examples:"
    echo "  ./scripts/logs.sh                    # Show all logs"
    echo "  ./scripts/logs.sh printke-api -f     # Follow API logs"
    echo "  ./scripts/logs.sh postgres --tail 50 # Show last 50 postgres logs"
    exit 0
fi

echo "======================================"
echo "PrintKe Infrastructure Logs"
echo "======================================"
echo ""

# If no service specified, show all logs
if [ -z "$1" ]; then
    docker compose logs --tail=100
else
    docker compose logs "$@"
fi
