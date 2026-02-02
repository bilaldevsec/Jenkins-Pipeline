#!/bin/bash
# -------------------------------------------------------------------------
# SCRIPT: scripts/rollback.sh
# PURPOSE: Restores the application from a specific backup tarball.
# USAGE: ./rollback.sh <VERSION_ID>
# EXAMPLE: ./rollback.sh 25 (Restores build #25)
# EXAMPLE: ./rollback.sh latest (Restores the state before the last deploy)
# -------------------------------------------------------------------------

VERSION=$1
BACKUP_DIR="/var/backups/myapp"

if [ -z "$VERSION" ]; then
    echo "Usage: ./rollback.sh <BUILD_ID|latest>"
    exit 1
fi

echo "⚠️  INITIATING ROLLBACK TO VERSION: $VERSION"

# Determine which file to restore
if [ "$VERSION" == "latest" ]; then
    BACKUP_FILE="${BACKUP_DIR}/backup_latest.tar.gz"
else
    BACKUP_FILE="${BACKUP_DIR}/backup_${VERSION}.tar.gz"
fi

# Check if backup exists
if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ Backup file not found: $BACKUP_FILE"
    exit 1
fi

# RESTORE
echo "📦 Extracting backup..."
# -C /var/www tells tar to extract files into the web root
tar -xzf "$BACKUP_FILE" -C /var/www/

# RESTART SERVICES
echo "🔄 Restarting services to apply rollback..."
pm2 reload nest-backend
sudo service nginx reload

echo "✅ Rollback Completed Successfully."
