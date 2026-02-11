#!/bin/bash
#
# Bootstrap the project from scratch.
#
# This script:
#   1. Prompts for project name and theme name (first run only)
#   2. Checks for and installs missing dependencies
#   3. Starts DDEV (PHP, MariaDB, Nginx)
#   4. Downloads WordPress core
#   5. Installs Composer dependencies (root + theme)
#   6. Installs npm dependencies
#   7. Builds frontend assets
#

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$PROJECT_ROOT"

info() { echo -e "${BLUE}[INFO]${NC} $1"; }
ok() { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
fail() { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# Portable in-place sed (macOS requires -i '', GNU sed requires -i)
sedi() {
	if [[ "$OSTYPE" == darwin* ]]; then
		sedi "$@"
	else
		sed -i "$@"
	fi
}

step() {
	echo ""
	echo -e "${BOLD}→ $1${NC}"
}

# Get the DDEV primary URL (available after ddev start)
get_site_url() {
	ddev describe -j 2>/dev/null | grep -o '"primary_url":"[^"]*"' | cut -d'"' -f4 || echo "http://${PROJECT_NAME}.ddev.site"
}

# Convert slug to title case: "my-cool-theme" → "My Cool Theme"
to_title_case() {
	echo "$1" | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2)}1'
}

# --------------------------------------------------------------------------
# Project naming (first run only)
# --------------------------------------------------------------------------
configure_project() {
	if [ ! -d "web/wp-content/themes/base-theme" ]; then
		return 0
	fi

	echo ""
	echo -e "${BOLD}Project Configuration${NC}"
	echo ""

	# Project name
	read -rp "  Project name (used for URL, e.g. my-site → http://my-site.ddev.site): " PROJECT_NAME
	PROJECT_NAME="${PROJECT_NAME:-wp-boilerplate-v3}"
	# Sanitize: lowercase, replace spaces/underscores with hyphens
	PROJECT_NAME=$(echo "$PROJECT_NAME" | tr '[:upper:]' '[:lower:]' | sed 's/[_ ]/-/g; s/[^a-z0-9-]//g')

	# Theme name
	read -rp "  Theme name (slug, e.g. my-theme): " THEME_NAME
	THEME_NAME="${THEME_NAME:-base-theme}"
	THEME_NAME=$(echo "$THEME_NAME" | tr '[:upper:]' '[:lower:]' | sed 's/[_ ]/-/g; s/[^a-z0-9-]//g')

	THEME_DISPLAY=$(to_title_case "$THEME_NAME")

	echo ""
	info "Project:  ${PROJECT_NAME} → http://${PROJECT_NAME}.ddev.site"
	info "Theme:    ${THEME_NAME} (${THEME_DISPLAY})"
	echo ""
	read -rp "  Look good? (y/n): " confirm
	if [[ "$confirm" != "y" ]]; then
		fail "Setup cancelled."
	fi

	step "Renaming project..."

	# --- DDEV config ---
	sedi "s/wp-boilerplate-v3/${PROJECT_NAME}/g" .ddev/config.yaml

	# --- package.json ---
	sedi "s/modern-wp-boilerplate-v3/${PROJECT_NAME}/g" package.json

	# --- Playwright config ---
	sedi "s/wp-boilerplate-v3/${PROJECT_NAME}/g" playwright.config.ts

	# --- Setup scripts ---
	sedi "s/wp-boilerplate-v3/${PROJECT_NAME}/g" scripts/setup/setup-project.sh
	sedi "s/wp-boilerplate-v3/${PROJECT_NAME}/g" scripts/sync/sync-from-prod.sh

	# --- Vite configs ---
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" vite.config.ts
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" vite.blocks.config.ts

	# --- CSS source paths ---
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" src/css/frontend.css
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" src/css/admin.css

	# --- Block text domains ---
	while IFS= read -r -d '' f; do sedi "s/base-theme/${THEME_NAME}/g" "$f"; done < <(find src/blocks -name 'block.json' -print0)

	# --- CI/CD workflows ---
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" .github/workflows/deploy-to-prod.yml
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" .github/workflows/preview-deploy.yml

	# --- Verify tools script ---
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" scripts/setup/verify-tools.sh

	# --- Block scaffold script ---
	sedi "s/base-theme/${THEME_NAME}/g" scripts/theme/create-block.sh

	# --- .gitignore ---
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" .gitignore

	# --- .prettierignore ---
	sedi "s|themes/base-theme|themes/${THEME_NAME}|g" .prettierignore

	# --- README ---
	sedi "s|base-theme|${THEME_NAME}|g" README.md

	# --- Theme files ---
	THEME_DIR="web/wp-content/themes/base-theme"
	sedi "s/Theme Name: Base Theme/Theme Name: ${THEME_DISPLAY}/" "${THEME_DIR}/style.css"
	sedi "s/base-theme/${THEME_NAME}/g" "${THEME_DIR}/style.css"
	sedi "s/base-theme/${THEME_NAME}/g" "${THEME_DIR}/functions.php"
	sedi "s/base-theme/${THEME_NAME}/g" "${THEME_DIR}/composer.json"
	sedi "s/base-theme/${THEME_NAME}/g" "${THEME_DIR}/inc/register-menus.php"
	while IFS= read -r -d '' f; do sedi "s/base-theme/${THEME_NAME}/g" "$f"; done < <(find "${THEME_DIR}/blocks" -name 'block.json' -print0 2>/dev/null) || true

	# --- Rename theme directory ---
	if [ "$THEME_NAME" != "base-theme" ]; then
		mv "web/wp-content/themes/base-theme" "web/wp-content/themes/${THEME_NAME}"
		ok "Theme directory renamed to ${THEME_NAME}"
	fi

	ok "Project renamed"
}

# --------------------------------------------------------------------------
# Detect current theme name (for subsequent runs)
# --------------------------------------------------------------------------
detect_theme() {
	local theme_dir
	theme_dir=$(find web/wp-content/themes -maxdepth 1 -mindepth 1 -type d ! -name 'twenty*' ! -name 'index.php' | head -1)
	if [ -n "$theme_dir" ]; then
		basename "$theme_dir"
	else
		echo "base-theme"
	fi
}

# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------
configure_project

THEME_NAME=$(detect_theme)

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
ddev exec composer install --no-interaction --working-dir="web/wp-content/themes/${THEME_NAME}"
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
