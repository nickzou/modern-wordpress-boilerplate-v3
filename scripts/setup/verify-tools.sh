#!/bin/bash
#
# Verify that the development environment is properly configured.
#

set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

PASS=0
FAIL=0

check() {
    if eval "$2" &>/dev/null; then
        echo -e "${GREEN}[PASS]${NC} $1"
        ((PASS++))
    else
        echo -e "${RED}[FAIL]${NC} $1"
        ((FAIL++))
    fi
}

echo "Verifying development environment..."
echo ""

check "Node.js installed" "command -v node"
check "npm installed" "command -v npm"
check "PHP installed" "command -v php"
check "Composer installed" "command -v composer"
check "DDEV installed" "command -v ddev"
check "node_modules exists" "test -d node_modules"
check "Theme vendor exists" "test -d web/wp-content/themes/base-theme/vendor"
check "Vite config exists" "test -f vite.config.ts"
check "package.json exists" "test -f package.json"
check "tsconfig.json exists" "test -f tsconfig.json"

echo ""
echo "Results: ${PASS} passed, ${FAIL} failed"

if [ $FAIL -gt 0 ]; then
    exit 1
fi
