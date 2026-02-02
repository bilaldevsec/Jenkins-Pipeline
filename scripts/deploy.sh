#!/bin/bash
# -------------------------------------------------------------------------
# SCRIPT: scripts/deploy.sh
# PURPOSE: Automates backup, deployment, health check, and auto-rollback.
# USAGE: ./deploy.sh <BUILD_ID> <WORKSPACE_PATH>
# -------------------------------------------------------------------------

BUILD_ID=$1
WORKSPACE=$2

# CONFIGURATION
BACKEND_DEST="/var/www/nestjs-backend"
FRONTEND_DEST="/var/www/react-frontend"
BACKUP_DIR="/var/backups/myapp"
ROLLBACK_SCRIPT="$(dirname "$0")/rollback.sh" # Path to rollback.sh in the same folder

# LOGGING
log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"; }

log "🚀 Starting Deployment for Build #$BUILD_ID"

# --- STEP 1: BACKUP ---
log "📦 Creating backup of current version..."
# We create a tarball of the currently running app
tar -czf "${BACKUP_DIR}/backup_latest.tar.gz" -C /var/www nestjs-backend react-frontend

# Also save a versioned backup for historical manual rollback
cp "${BACKUP_DIR}/backup_latest.tar.gz" "${BACKUP_DIR}/backup_${BUILD_ID}.tar.gz"

if [ $? -ne 0 ]; then
    log "❌ Backup failed. Aborting deployment to protect system."
    exit 1
fi

# --- STEP 2: DEPLOY BACKEND ---
log "📂 Deploying Backend..."
# Sync files, excluding node_modules to ensure a clean install of dependencies
rsync -a --delete --exclude 'node_modules' ${WORKSPACE}/backend/ ${BACKEND_DEST}/

cd ${BACKEND_DEST}
log "📦 Installing Backend Production Dependencies..."
npm install --production

# --- STEP 3: DEPLOY FRONTEND ---
log "📂 Deploying Frontend..."
rsync -a --delete ${WORKSPACE}/frontend/build/ ${FRONTEND_DEST}/

# --- STEP 4: RESTART SERVICES ---
log "🔄 Restarting Services..."
# Reload PM2 (Backend). If not running, start it.
pm2 reload nest-backend || pm2 start dist/main.js --name "nest-backend"
# Reload Nginx (Frontend)
sudo service nginx reload

# --- STEP 5: HEALTH CHECK & ROLLBACK ---
log "🏥 Performing Health Check..."
sleep 10 # Give the server time to boot

# Check if Backend is responding (Assuming port 3000)
# Returns HTTP Status Code (e.g., 200, 404, 502)
HTTP_STATUS=$(curl -o /dev/null -s -w "%{http_code}\n" http://localhost:3000)

if [ "$HTTP_STATUS" != "000" ]; then
    log "✅ Health Check Passed! Deployment Successful."
    exit 0
else
    log "❌ Health Check Failed (Server not responding). Triggering Rollback..."
    
    # CALL THE ROLLBACK SCRIPT
    if [ -f "$ROLLBACK_SCRIPT" ]; then
        bash "$ROLLBACK_SCRIPT" "latest"
    else
        log "❌ Critical: Rollback script not found at $ROLLBACK_SCRIPT"
        exit 1
    fi
    
    # Fail the build so Jenkins knows
    exit 1 
fi
