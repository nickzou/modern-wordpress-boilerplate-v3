#!/bin/bash
#
# Initialize and apply Terraform infrastructure.
#
# Usage:
#   ./infrastructure/scripts/create-infra.sh
#

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

INFRA_DIR="$(cd "$(dirname "$0")/.." && pwd)"

# Check for Terraform
if ! command -v terraform &>/dev/null; then
    echo -e "${RED}Error: Terraform is not installed.${NC}"
    echo "Install from: https://www.terraform.io/downloads"
    exit 1
fi

# Check for required files
if [ ! -f "$INFRA_DIR/main.tf" ]; then
    echo -e "${RED}Error: main.tf not found in $INFRA_DIR${NC}"
    exit 1
fi

if [ ! -f "$INFRA_DIR/terraform.tfvars" ]; then
    echo -e "${YELLOW}Warning: terraform.tfvars not found.${NC}"
    echo "Create it from the example: cp infrastructure/terraform.tfvars.example infrastructure/terraform.tfvars"
    exit 1
fi

cd "$INFRA_DIR"

echo -e "${GREEN}Initializing Terraform...${NC}"
terraform init

echo -e "${GREEN}Validating configuration...${NC}"
terraform validate

echo -e "${GREEN}Planning changes...${NC}"
terraform plan

echo ""
read -p "Apply these changes? (y/N): " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "Aborted."
    exit 0
fi

echo -e "${GREEN}Applying changes...${NC}"
terraform apply -auto-approve

echo ""
echo -e "${GREEN}Infrastructure deployed successfully!${NC}"
echo ""
echo "Outputs:"
terraform output
