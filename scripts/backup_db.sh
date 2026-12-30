#!/bin/bash
set -o pipefail

BACKUP_DIR="/var/backups/db"
DB_NAME="db_16606"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="$BACKUP_DIR/${DB_NAME}_${TIMESTAMP}.sql.gz"

mariadb-dump --defaults-extra-file=/root/.my.cnf "$DB_NAME" | gzip > "$BACKUP_FILE" || { rm -f "$BACKUP_FILE"; exit 1; }

# Hapus backup yang lebih lama dari 7 hari
find "$BACKUP_DIR" -type f -name "${DB_NAME}_*.sql.gz" -mtime +7 -delete
