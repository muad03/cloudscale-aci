#!/usr/bin/env bash
# Run once, before the first "terraform init".
# Creates the private container that keeps this project's Terraform state.
# The storage account already exists (it was created for the course projects).
set -euo pipefail

RESOURCE_GROUP="muad-aladl-tfstate-rg"
STORAGE_ACCOUNT="tfstatemuad3719"

KEY=$(az storage account keys list --resource-group "$RESOURCE_GROUP" \
  --account-name "$STORAGE_ACCOUNT" --query "[0].value" --output tsv)

az storage container create --name tfstate-project2 \
  --account-name "$STORAGE_ACCOUNT" --account-key "$KEY" --output table
