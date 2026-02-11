#!/bin/bash
#
# Bootstrap the project from scratch.
#
# This script:
#   1. Checks for and installs missing dependencies
#   2. Starts DDEV (PHP, MariaDB, Nginx)
#   3. Downloads WordPress core
#   4. Installs Composer dependencies (root + theme)
#   5. Installs npm dependencies
#   6. Builds frontend assets
#

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$PROJECT_ROOT"

info() { echo -e "${BLUE}[INFO]${NC} $1"; }
ok() { echo -e "${GREEN}[OK]${NC} $1"; }
fail() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

step() {
	echo ""
	echo -e "${BOLD}→ $1${NC}"
}

# Get the DDEV primary URL (available after ddev start)
get_site_url() {
	ddev describe -j 2>/dev/null | grep -o '"primary_url":"[^"]*"' | cut -d'"' -f4 || echo "http://wp-boilerplate-v3.ddev.site"
}

# --------------------------------------------------------------------------
# Preflight — install missing dependencies
# --------------------------------------------------------------------------
step "Checking dependencies..."
bash "$PROJECT_ROOT/scripts/setup/install-prereqs.sh"

# --------------------------------------------------------------------------
# DDEV
# --------------------------------------------------------------------------
step "Starting DDEV..."
ddev start
ok "DDEV is running"

# --------------------------------------------------------------------------
# WordPress core
# --------------------------------------------------------------------------
step "Downloading WordPress core..."
if [ -f "web/wp-includes/version.php" ]; then
	ok "WordPress core already downloaded"
else
	ddev wp core download
	ok "WordPress core downloaded"
fi

# --------------------------------------------------------------------------
# Composer (inside DDEV)
# --------------------------------------------------------------------------
step "Installing root Composer dependencies (Pest, PHPStan)..."
ddev composer install --no-interaction
ok "Root Composer dependencies installed"

step "Installing theme Composer dependencies (BladeOne)..."
ddev exec composer install --no-interaction --working-dir=web/wp-content/themes/base-theme
ok "Theme Composer dependencies installed"

# --------------------------------------------------------------------------
# npm
# --------------------------------------------------------------------------
step "Installing npm dependencies..."
npm install
ok "npm dependencies installed"

# --------------------------------------------------------------------------
# Build
# --------------------------------------------------------------------------
step "Building frontend assets..."
npm run build
ok "Assets built"

# --------------------------------------------------------------------------
# Done
# --------------------------------------------------------------------------
SITE_URL=$(get_site_url)

echo ""
echo -e "${GREEN}${BOLD}Project is ready!${NC}"
echo ""
echo "  Next steps:"
echo ""
echo "    1. Open ${SITE_URL}"
echo "    2. Complete the WordPress install wizard"
echo "    3. Activate the theme in Appearance > Themes"
echo "    4. Start developing: npm run watch"
echo ""
