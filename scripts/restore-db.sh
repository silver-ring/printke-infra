#!/bin/bash
# PrintKe Infrastructure - Database Restore Script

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

BACKUP_DIR="$PROJECT_DIR/backups"

echo "======================================"
echo "PrintKe Database Restore"
echo "======================================"
echo ""

# Check if backup file is provided
if [ -z "$1" ]; then
    echo "Usage: ./scripts/restore-db.sh <backup_file>"
    echo ""
    echo "Available backups:"
    ls -lh "$BACKUP_DIR"/printke_db_backup_*.sql.gz 2>/dev/null || echo "No backups found"
    exit 1
fi

BACKUP_FILE="$1"

# If only filename provided, add backup directory
if [ ! -f "$BACKUP_FILE" ]; then
    BACKUP_FILE="$BACKUP_DIR/$1"
fi

# Check if backup file exists
if [ ! -f "$BACKUP_FILE" ]; then
    echo "Error: Backup file not found: $BACKUP_FILE"
    exit 1
fi

echo "Backup file: $BACKUP_FILE"
echo ""

# Confirm restore
read -p "This will replace the current database. Continue? (yes/no): " -r
if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
    echo "Restore cancelled."
    exit 0
fi

# Check if postgres container is running
if ! docker compose ps postgres | grep -q "Up"; then
    echo "Error: PostgreSQL container is not running!"
    echo "Please start the services first: ./scripts/start.sh"
    exit 1
fi

echo ""
echo "Restoring database..."

# Decompress and restore
if [[ $BACKUP_FILE == *.gz ]]; then
    gunzip -c "$BACKUP_FILE" | docker compose exec -T postgres psql \
        -U "${POSTGRES_USER}" \
        -d "${POSTGRES_DB}"
else
    docker compose exec -T postgres psql \
        -U "${POSTGRES_USER}" \
        -d "${POSTGRES_DB}" < "$BACKUP_FILE"
fi

echo ""
echo "======================================"
echo "Database restored successfully!"
echo "======================================"
