#!/bin/bash
#
# Verify and install prerequisites for the project.
#
# Prerequisites:
#   - Node.js (version from .nvmrc)
#   - npm
#   - PHP >= 8.4
#   - Composer
#   - DDEV
#

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

check_command() {
    if command -v "$1" &>/dev/null; then
        echo -e "${GREEN}[OK]${NC} $1 is installed: $($1 --version 2>&1 | head -1)"
        return 0
    else
        echo -e "${RED}[MISSING]${NC} $1 is not installed"
        return 1
    fi
}

echo "Checking prerequisites..."
echo ""

MISSING=0

check_command node || MISSING=1
check_command npm || MISSING=1
check_command php || MISSING=1
check_command composer || MISSING=1
check_command ddev || MISSING=1

echo ""

# Check Node.js version matches .nvmrc
if command -v node &>/dev/null; then
    EXPECTED_NODE=$(cat .nvmrc 2>/dev/null | tr -d '[:space:]')
    ACTUAL_NODE=$(node -v | sed 's/v//' | cut -d. -f1)
    if [ "$ACTUAL_NODE" = "$EXPECTED_NODE" ]; then
        echo -e "${GREEN}[OK]${NC} Node.js major version matches .nvmrc ($EXPECTED_NODE)"
    else
        echo -e "${YELLOW}[WARN]${NC} Node.js version $ACTUAL_NODE does not match .nvmrc ($EXPECTED_NODE)"
        echo "       Run: nvm install && nvm use"
    fi
fi

echo ""

if [ $MISSING -eq 0 ]; then
    echo -e "${GREEN}All prerequisites are installed!${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. ddev start"
    echo "  2. npm install"
    echo "  3. npm run dev"
else
    echo -e "${RED}Some prerequisites are missing.${NC}"
    echo ""
    echo "Install missing tools:"
    echo "  Node.js:   https://nodejs.org/ or use nvm"
    echo "  Composer:   https://getcomposer.org/"
    echo "  DDEV:       https://ddev.readthedocs.io/en/stable/"
    exit 1
fi
