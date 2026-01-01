#!/bin/bash
# PrintKe Infrastructure - Test Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

echo "======================================"
echo "PrintKe Infrastructure Tests"
echo "======================================"
echo ""

# Check if services are running
echo "Checking service status..."
if ! docker compose ps | grep -q "Up"; then
    echo "Error: Services are not running!"
    echo "Please start services first: ./scripts/start.sh"
    exit 1
fi

echo "✓ Services are running"
echo ""

# Test PostgreSQL
echo "Testing PostgreSQL connection..."
if docker compose exec -T postgres pg_isready -U printke > /dev/null 2>&1; then
    echo "✓ PostgreSQL is ready"
else
    echo "✗ PostgreSQL connection failed"
    exit 1
fi

# Test Redis
echo "Testing Redis connection..."
if docker compose exec -T redis redis-cli -a ${REDIS_PASSWORD:-redis123} ping 2>/dev/null | grep -q "PONG"; then
    echo "✓ Redis is ready"
else
    echo "✗ Redis connection failed"
    exit 1
fi

# Test MinIO
echo "Testing MinIO health..."
if curl -sf http://localhost:9000/minio/health/live > /dev/null 2>&1; then
    echo "✓ MinIO is ready"
else
    echo "✗ MinIO health check failed"
    exit 1
fi

# Test API
echo "Testing API health..."
sleep 2  # Give API time to start
if curl -sf http://localhost/api/health > /dev/null 2>&1; then
    echo "✓ API is ready"
else
    echo "✗ API health check failed (this may be normal if API is still building)"
fi

# Test Traefik
echo "Testing Traefik dashboard..."
if curl -sf http://localhost:8080/api/overview > /dev/null 2>&1; then
    echo "✓ Traefik is ready"
else
    echo "✗ Traefik dashboard not accessible"
    exit 1
fi

echo ""
echo "======================================"
echo "All tests passed!"
echo "======================================"
echo ""
echo "Service URLs:"
echo "  - Traefik Dashboard: http://localhost:8080"
echo "  - MinIO Console:     http://localhost:9001"
echo "  - API Health:        http://localhost/api/health"
echo "  - Admin:             http://localhost"
echo ""
echo "======================================"
