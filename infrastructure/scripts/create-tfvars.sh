#!/bin/bash
#
# Convert TF_ prefixed environment variables from .env to terraform.tfvars.
#
# Usage:
#   ./infrastructure/scripts/create-tfvars.sh
#

set -euo pipefail

ENV_FILE=".env"
OUTPUT_FILE="infrastructure/terraform.tfvars"

if [ ! -f "$ENV_FILE" ]; then
    echo "Error: .env file not found."
    exit 1
fi

echo "# Auto-generated from .env — do not edit directly" > "$OUTPUT_FILE"
echo "# Generated at: $(date)" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

while IFS='=' read -r key value; do
    # Skip comments and empty lines
    [[ -z "$key" || "$key" =~ ^# ]] && continue

    # Only process TF_ prefixed variables
    if [[ "$key" == TF_VAR_* ]]; then
        # Remove the TF_VAR_ prefix
        tf_key="${key#TF_VAR_}"

        # Remove surrounding quotes from value
        value="${value%\"}"
        value="${value#\"}"
        value="${value%\'}"
        value="${value#\'}"

        # Determine type and write
        if [[ "$value" =~ ^[0-9]+$ ]]; then
            echo "$tf_key = $value" >> "$OUTPUT_FILE"
        elif [[ "$value" == "true" || "$value" == "false" ]]; then
            echo "$tf_key = $value" >> "$OUTPUT_FILE"
        else
            echo "$tf_key = \"$value\"" >> "$OUTPUT_FILE"
        fi
    fi
done < "$ENV_FILE"

echo "Terraform variables written to $OUTPUT_FILE"
