#!/bin/bash
# PrintKe Infrastructure - Database Backup Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

# Load environment variables
if [ -f .env ]; then
    source .env
else
    echo "Error: .env file not found!"
    exit 1
fi

# Create backup directory
BACKUP_DIR="$PROJECT_DIR/backups"
mkdir -p "$BACKUP_DIR"

# Generate backup filename with timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/printke_db_backup_${TIMESTAMP}.sql"

echo "======================================"
echo "PrintKe Database Backup"
echo "======================================"
echo ""
echo "Backup file: $BACKUP_FILE"
echo ""

# Check if postgres container is running
if ! docker compose ps postgres | grep -q "Up"; then
    echo "Error: PostgreSQL container is not running!"
    echo "Please start the services first: ./scripts/start.sh"
    exit 1
fi

# Create database backup
echo "Creating database backup..."
docker compose exec -T postgres pg_dump \
    -U "${POSTGRES_USER}" \
    -d "${POSTGRES_DB}" \
    --clean \
    --if-exists \
    --no-owner \
    --no-privileges \
    > "$BACKUP_FILE"

# Compress backup
echo "Compressing backup..."
gzip "$BACKUP_FILE"
BACKUP_FILE="${BACKUP_FILE}.gz"

# Get file size
FILESIZE=$(du -h "$BACKUP_FILE" | cut -f1)

echo ""
echo "======================================"
echo "Backup completed successfully!"
echo "======================================"
echo ""
echo "Backup file: $BACKUP_FILE"
echo "File size:   $FILESIZE"
echo ""

# Keep only last 7 backups
echo "Cleaning old backups (keeping last 7)..."
cd "$BACKUP_DIR"
ls -t printke_db_backup_*.sql.gz | tail -n +8 | xargs -r rm

echo ""
echo "Available backups:"
ls -lh printke_db_backup_*.sql.gz 2>/dev/null || echo "No backups found"
echo ""
echo "======================================"
