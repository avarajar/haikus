#!/usr/bin/env bash
# =============================================================================
# db-restore.sh — Restore the haikus PostgreSQL database from a backup file.
#
# Usage:
#   ./scripts/db-restore.sh <backup-file>
#   ./scripts/db-restore.sh backups/haikus_20260413_143022.sql.gz
#
# Environment variables (all optional, with defaults):
#   PGHOST     — Database host         (default: localhost)
#   PGPORT     — Database port         (default: 5432)
#   PGUSER     — Database superuser    (default: postgres)
#   PGDATABASE — Database name         (default: haikus)
#   DB_OWNER   — Database owner role   (default: haikus)
# =============================================================================
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: $0 <backup-file>"
    echo "  e.g. $0 backups/haikus_20260413_143022.sql.gz"
    exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "ERROR: File not found: ${BACKUP_FILE}"
    exit 1
fi

PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-postgres}"
PGDATABASE="${PGDATABASE:-haikus}"
DB_OWNER="${DB_OWNER:-haikus}"

echo "=== WARNING ==="
echo "This will DROP and RECREATE the '${PGDATABASE}' database on ${PGHOST}:${PGPORT}."
read -r -p "Continue? [y/N] " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi

echo "Terminating existing connections to ${PGDATABASE}..."
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres -c \
    "SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '${PGDATABASE}' AND pid <> pg_backend_pid();" \
    > /dev/null 2>&1 || true

echo "Dropping and recreating ${PGDATABASE}..."
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres <<SQL
DROP DATABASE IF EXISTS ${PGDATABASE};
CREATE DATABASE ${PGDATABASE} OWNER ${DB_OWNER};
SQL

echo "Restoring from ${BACKUP_FILE}..."
if [[ "$BACKUP_FILE" == *.gz ]]; then
    gunzip -c "$BACKUP_FILE" | psql -h "$PGHOST" -p "$PGPORT" -U "$DB_OWNER" -d "$PGDATABASE" --quiet
else
    psql -h "$PGHOST" -p "$PGPORT" -U "$DB_OWNER" -d "$PGDATABASE" --quiet < "$BACKUP_FILE"
fi

echo "Restore complete."
