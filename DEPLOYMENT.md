
# Deployment & Rollback Documentation

## 1. Overview
This project uses a Jenkins Pipeline to deploy a NestJS Backend and React Frontend to a single Ubuntu server. It features automated building, testing, zero-downtime deployment (via PM2/Nginx), and auto-rollback.

## 2. Deployment Procedure (How to Deploy)

### Automated Deployment
1.  **Commit Code:** Push your changes to the `main` branch.
    ```bash
    git add .
    git commit -m "New feature description"
    git push origin main
    ```
2.  **Trigger Jenkins:**
    * If a Webhook is configured, Jenkins starts automatically.
    * Otherwise, go to Jenkins Dashboard > **My-First-Deployment** > **Build Now**.
3.  **Monitor:** Check the Console Output. The pipeline will:
    * Backup the current version.
    * Build new artifacts.
    * Deploy to `/var/www/`.
    * Check Health (curl localhost).

### Manual Deployment (If needed)
If Jenkins is down, you can run the script manually on the server:
```bash
./scripts/deploy.sh <BUILD_ID> <WORKSPACE_PATH>
