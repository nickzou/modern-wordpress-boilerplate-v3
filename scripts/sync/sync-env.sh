#!/bin/bash
#
# Sync .env file to DDEV environment.
#

set -euo pipefail

if [ ! -f .env ]; then
    echo "No .env file found. Copying from .env.example..."
    cp .env.example .env
    echo "Created .env from .env.example. Please update the values."
    exit 0
fi

echo ".env file exists. DDEV uses its own database configuration."
echo "Custom environment variables can be added to .ddev/config.yaml hooks."
