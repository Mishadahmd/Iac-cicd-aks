# Azure Storage Account Setup Script
# This script creates the necessary storage account and container for Terraform state management

#!/bin/bash

set -e

# Variables
RESOURCE_GROUP_NAME="rg-terraform-backend"
STORAGE_ACCOUNT_NAME="tfstate$(date +%s)"
CONTAINER_NAME="tfstate"
LOCATION="eastus"
ENVIRONMENT=$1  # Expect "uat" or "prod"

# Validate input
if [ -z "$ENVIRONMENT" ]; then
    echo "Usage: ./setup-backend.sh <uat|prod>"
    exit 1
fi

echo "Setting up Terraform backend for $ENVIRONMENT environment..."

# Create Resource Group
echo "Creating Resource Group: $RESOURCE_GROUP_NAME"
az group create \
    --name "$RESOURCE_GROUP_NAME" \
    --location "$LOCATION" \
    --tags Environment="$ENVIRONMENT" ManagedBy="Terraform" Purpose="TerraformState"

# Create Storage Account
echo "Creating Storage Account: $STORAGE_ACCOUNT_NAME"
az storage account create \
    --name "$STORAGE_ACCOUNT_NAME" \
    --resource-group "$RESOURCE_GROUP_NAME" \
    --location "$LOCATION" \
    --sku Standard_LRS \
    --kind StorageV2 \
    --https-only true \
    --default-action Deny \
    --bypass AzureServices \
    --tags Environment="$ENVIRONMENT" ManagedBy="Terraform" Purpose="TerraformState"

# Get Storage Account Key
STORAGE_ACCOUNT_KEY=$(az storage account keys list \
    --resource-group "$RESOURCE_GROUP_NAME" \
    --account-name "$STORAGE_ACCOUNT_NAME" \
    --query '[0].value' -o tsv)

# Create Container
echo "Creating Container: $CONTAINER_NAME"
az storage container create \
    --name "$CONTAINER_NAME" \
    --account-name "$STORAGE_ACCOUNT_NAME" \
    --account-key "$STORAGE_ACCOUNT_KEY"

# Enable versioning on storage account
echo "Enabling versioning on Storage Account"
az storage account blob-service-properties update \
    --account-name "$STORAGE_ACCOUNT_NAME" \
    --resource-group "$RESOURCE_GROUP_NAME" \
    --enable-versioning true \
    --enable-delete-retention true \
    --delete-retention-days 30

# Output configuration
echo ""
echo "===================================================="
echo "Backend Storage Account Setup Complete!"
echo "===================================================="
echo ""
echo "Add these values to your Azure DevOps Pipeline Variables:"
echo ""
echo "BACKEND_RESOURCE_GROUP: $RESOURCE_GROUP_NAME"
echo "BACKEND_STORAGE_ACCOUNT: $STORAGE_ACCOUNT_NAME"
echo "BACKEND_CONTAINER: $CONTAINER_NAME"
echo "BACKEND_KEY_$ENVIRONMENT: $ENVIRONMENT/terraform.tfstate"
echo ""
echo "Storage Account Key (for local development only):"
echo "ARM_ACCESS_KEY: $STORAGE_ACCOUNT_KEY"
echo ""
