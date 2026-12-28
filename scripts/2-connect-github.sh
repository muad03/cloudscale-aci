#!/usr/bin/env bash
# Run once, after the first "terraform apply" (the resource group must exist).
# Creates the identity that GitHub Actions uses to log in to Azure.
# There is no password: Azure trusts short-lived tokens from this repository only.
set -euo pipefail
export MSYS_NO_PATHCONV=1 # needed only in Git Bash on Windows

REPO="${1:-muad03/cloudscale-aci}"
IDENTITY="muad-aladl-proj2-github"
STATE_GROUP="muad-aladl-tfstate-rg"
STORAGE_ACCOUNT="tfstatemuad3719"
PROJECT_GROUP="muad-aladl-proj2-aci-rg"

# How GitHub names this repository inside its tokens
PREFIX=$(gh api "repos/$REPO/actions/oidc/customization/sub" --jq .sub_claim_prefix)
SUBSCRIPTION=$(az account show --query id --output tsv | tr -d '\r')

az identity create --name "$IDENTITY" --resource-group "$STATE_GROUP" --output none
PRINCIPAL=$(az identity show --name "$IDENTITY" --resource-group "$STATE_GROUP" --query principalId --output tsv | tr -d '\r')
CLIENT=$(az identity show --name "$IDENTITY" --resource-group "$STATE_GROUP" --query clientId --output tsv | tr -d '\r')
TENANT=$(az account show --query tenantId --output tsv | tr -d '\r')

# Trust two kinds of jobs: pull requests (plan) and the approved production job (apply)
trust() {
  az identity federated-credential create --name "$1" --identity-name "$IDENTITY" \
    --resource-group "$STATE_GROUP" --issuer https://token.actions.githubusercontent.com \
    --audiences api://AzureADTokenExchange --subject "$PREFIX:$2" --output none
}
trust github-pull-request pull_request
trust github-production environment:production

# Permission 1: change this project's resource group, and nothing else
allow() {
  az role assignment create --assignee-object-id "$PRINCIPAL" \
    --assignee-principal-type ServicePrincipal --role "$1" --scope "$2" --output none
}
allow "Contributor" "/subscriptions/$SUBSCRIPTION/resourceGroups/$PROJECT_GROUP"
# Permission 2: read and write this project's state file, and nothing else
allow "Storage Blob Data Contributor" "/subscriptions/$SUBSCRIPTION/resourceGroups/$STATE_GROUP/providers/Microsoft.Storage/storageAccounts/$STORAGE_ACCOUNT/blobServices/default/containers/tfstate-project2"

# These are identifiers, not passwords
gh secret set AZURE_CLIENT_ID --repo "$REPO" --body "$CLIENT"
gh secret set AZURE_TENANT_ID --repo "$REPO" --body "$TENANT"
gh secret set AZURE_SUBSCRIPTION_ID --repo "$REPO" --body "$SUBSCRIPTION"
