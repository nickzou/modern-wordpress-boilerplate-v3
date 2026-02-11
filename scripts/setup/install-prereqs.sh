#!/bin/bash
#
# Check for required dependencies and install them if missing.
#
# Host machine requirements:
#   1. Docker (any provider: Docker Desktop, Colima, OrbStack)
#   2. DDEV
#   3. Node.js (version from .nvmrc)
#
# Everything else (PHP, Composer, MariaDB, Nginx) runs inside the DDEV container.
#

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

info() { echo -e "${BLUE}[INFO]${NC} $1"; }
ok() { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
fail() { echo -e "${RED}[ERROR]${NC} $1"; }

# --------------------------------------------------------------------------
# Docker
# --------------------------------------------------------------------------
install_docker() {
	if command -v docker &>/dev/null; then
		ok "Docker is installed: $(docker --version)"
		return 0
	fi

	warn "Docker is not installed."
	echo ""
	echo "  Docker is required but has multiple providers. Please install one:"
	echo ""
	echo "    Docker Desktop:  https://www.docker.com/products/docker-desktop/"
	if [[ "$OSTYPE" == darwin* ]]; then
		echo "    OrbStack:        brew install orbstack"
		echo "    Colima:          brew install colima && colima start"
	else
		echo "    Docker Engine:   https://docs.docker.com/engine/install/"
	fi
	echo ""
	read -rp "  Have you installed Docker? (y/n): " answer
	if [[ "$answer" != "y" ]]; then
		fail "Docker is required. Please install it and re-run this script."
		exit 1
	fi

	if ! command -v docker &>/dev/null; then
		fail "Docker still not found in PATH. Please restart your terminal and try again."
		exit 1
	fi

	ok "Docker is installed: $(docker --version)"
}

# --------------------------------------------------------------------------
# DDEV
# --------------------------------------------------------------------------
install_ddev() {
	if command -v ddev &>/dev/null; then
		ok "DDEV is installed: $(ddev --version | head -1)"
		return 0
	fi

	info "DDEV is not installed. Installing..."

	if command -v brew &>/dev/null; then
		brew install ddev/ddev/ddev
	else
		curl -fsSL https://raw.githubusercontent.com/ddev/ddev/master/scripts/install_ddev.sh | bash
	fi

	if ! command -v ddev &>/dev/null; then
		fail "DDEV installation failed. Install manually: https://ddev.readthedocs.io/en/stable/users/install/"
		exit 1
	fi

	ok "DDEV installed: $(ddev --version | head -1)"
}

# --------------------------------------------------------------------------
# Node.js
# --------------------------------------------------------------------------
install_node() {
	local expected_version
	expected_version=$(cat "$PROJECT_ROOT/.nvmrc" 2>/dev/null | tr -d '[:space:]')

	if command -v node &>/dev/null; then
		local actual_version
		actual_version=$(node -v | sed 's/v//' | cut -d. -f1)

		if [[ "$actual_version" == "$expected_version" ]]; then
			ok "Node.js v${actual_version} matches .nvmrc"
			return 0
		else
			warn "Node.js v${actual_version} installed, but .nvmrc requires v${expected_version}"
		fi
	else
		warn "Node.js is not installed."
	fi

	# Try nvm first
	if command -v nvm &>/dev/null || [[ -s "$HOME/.nvm/nvm.sh" ]]; then
		info "Found nvm. Installing Node.js v${expected_version}..."
		# shellcheck disable=SC1091
		[[ -s "$HOME/.nvm/nvm.sh" ]] && source "$HOME/.nvm/nvm.sh"
		nvm install "$expected_version"
		nvm use "$expected_version"
		ok "Node.js installed via nvm: $(node -v)"
		return 0
	fi

	# Try fnm
	if command -v fnm &>/dev/null; then
		info "Found fnm. Installing Node.js v${expected_version}..."
		fnm install "$expected_version"
		fnm use "$expected_version"
		ok "Node.js installed via fnm: $(node -v)"
		return 0
	fi

	# Neither found — offer to install nvm
	warn "No Node.js version manager found."
	echo ""
	echo "  Options:"
	echo "    nvm:    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.0/install.sh | bash"
	if command -v brew &>/dev/null; then
		echo "    fnm:    brew install fnm"
	else
		echo "    fnm:    curl -fsSL https://fnm.vercel.app/install | bash"
	fi
	echo "    Direct: https://nodejs.org/"
	echo ""
	read -rp "  Install nvm now? (y/n): " answer
	if [[ "$answer" == "y" ]]; then
		curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.0/install.sh | bash
		# shellcheck disable=SC1091
		source "$HOME/.nvm/nvm.sh"
		nvm install "$expected_version"
		nvm use "$expected_version"
		ok "Node.js installed via nvm: $(node -v)"
	else
		fail "Node.js v${expected_version} is required. Please install it and re-run this script."
		exit 1
	fi
}

# --------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------
echo ""
echo -e "${BOLD}Checking dependencies...${NC}"
echo ""

install_docker
install_ddev
install_node

echo ""
echo -e "${GREEN}${BOLD}All dependencies installed.${NC}"
echo ""
echo -e "Run ${BOLD}npm run setup${NC} to bootstrap the project."
