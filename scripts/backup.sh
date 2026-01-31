#!/bin/bash
BACKUP_DIR="./backups/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

# Backup config volume
docker run --rm \
  -v openclaw-config:/source \
  -v "$(pwd)/$BACKUP_DIR:/backup" \
  alpine tar -czf "/backup/config.tar.gz" -C /source .

# Backup workspace volume
docker run --rm \
  -v openclaw-workspace:/source \
  -v "$(pwd)/$BACKUP_DIR:/backup" \
  alpine tar -czf "/backup/workspace.tar.gz" -C /source .

echo "Backup completed: $BACKUP_DIR"
