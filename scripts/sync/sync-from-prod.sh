#!/bin/bash
#
# Sync database and uploads from production to local DDEV environment.
#
# Usage:
#   ./scripts/sync/sync-from-prod.sh
#
# Requires:
#   - SSH access to production server
#   - DDEV running locally
#

set -euo pipefail

# Load environment
if [ -f .env ]; then
    source .env
fi

SSH_HOST="${DEPLOY_HOST:?Set DEPLOY_HOST in .env}"
SSH_USER="${DEPLOY_USER:-automator}"

echo "Syncing from production..."

# Sync uploads
echo "Syncing uploads..."
rsync -avz --progress \
    "${SSH_USER}@${SSH_HOST}:/opt/wordpress/wordpress/production/wp-content/uploads/" \
    "web/wp-content/uploads/"

# Export and import database
echo "Exporting production database..."
ssh "${SSH_USER}@${SSH_HOST}" "docker exec wordpress_db mysqldump -u root -p\${MYSQL_ROOT_PASSWORD} wordpress" > /tmp/prod-db.sql

echo "Importing into DDEV..."
ddev import-db --file=/tmp/prod-db.sql

# Update URLs in database
echo "Updating URLs..."
ddev wp search-replace "https://${DOMAIN:-example.com}" "https://wp-boilerplate-v3.ddev.site"

echo "Sync complete!"
rm -f /tmp/prod-db.sql
