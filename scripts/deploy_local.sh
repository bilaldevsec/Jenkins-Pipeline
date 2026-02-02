#!/bin/bash

# USAGE: ./deploy_local.sh <BUILD_ID> <WORKSPACE_PATH>
BUILD_ID=$1
WORKSPACE=$2

# Paths where the app should live
BACKEND_DEST="/var/www/nestjs-backend"
FRONTEND_DEST="/var/www/react-frontend"
BACKUP_DIR="/var/backups/myapp"

echo "🚀 Starting Deployment for Build #$BUILD_ID"

# --- 1. BACKUP ---
echo "📦 Backing up current version..."
# Zip the current running app just in case we need to rollback
tar -czf "${BACKUP_DIR}/backup_${BUILD_ID}.tar.gz" -C /var/www nestjs-backend react-frontend

# --- 2. DEPLOY BACKEND ---
echo "📂 Deploying Backend..."
# Copy files from Jenkins workspace to the actual server folder
# We exclude node_modules to keep the copy fast
rsync -a --delete --exclude 'node_modules' ${WORKSPACE}/backend/ ${BACKEND_DEST}/

cd ${BACKEND_DEST}
echo "📦 Installing Backend Dependencies..."
npm install --production

# --- 3. DEPLOY FRONTEND ---
echo "📂 Deploying Frontend..."
# Copy the built React files to the Nginx folder
rsync -a --delete ${WORKSPACE}/frontend/build/ ${FRONTEND_DEST}/

# --- 4. RESTART SERVICES ---
echo "🔄 Restarting Applications..."

# Restart NestJS (PM2)
# If the app 'nest-backend' is running, reload it. If not, start it.
pm2 reload nest-backend || pm2 start dist/main.js --name "nest-backend"

# Reload Nginx to serve new frontend
sudo service nginx reload

echo "✅ Deployment Successful!"
