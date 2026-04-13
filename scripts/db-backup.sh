#!/usr/bin/env bash
# =============================================================================
# db-backup.sh — Dump the haikus PostgreSQL database to a compressed file.
#
# Usage:
#   ./scripts/db-backup.sh
#
# Environment variables (all optional, with defaults):
#   PGHOST     — Database host         (default: localhost)
#   PGPORT     — Database port         (default: 5432)
#   PGUSER     — Database user         (default: haikus)
#   PGDATABASE — Database name         (default: haikus)
#   BACKUP_DIR — Output directory      (default: ./backups)
# =============================================================================
set -euo pipefail

PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-haikus}"
PGDATABASE="${PGDATABASE:-haikus}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
FILENAME="${PGDATABASE}_${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

echo "Backing up ${PGDATABASE}@${PGHOST}:${PGPORT} as ${PGUSER}..."

pg_dump \
    -h "$PGHOST" \
    -p "$PGPORT" \
    -U "$PGUSER" \
    -d "$PGDATABASE" \
    --no-owner \
    --no-acl \
    --clean \
    --if-exists \
    | gzip > "${BACKUP_DIR}/${FILENAME}"

SIZE=$(du -h "${BACKUP_DIR}/${FILENAME}" | cut -f1)
echo "Backup complete: ${BACKUP_DIR}/${FILENAME} (${SIZE})"
