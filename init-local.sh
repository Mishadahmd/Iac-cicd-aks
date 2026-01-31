#!/bin/bash

# Quick start script to initialize Terraform locally
# This script helps set up local Terraform development environment

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENVIRONMENT=${1:-"uat"}

if [ "$ENVIRONMENT" != "uat" ] && [ "$ENVIRONMENT" != "prod" ]; then
    echo "Usage: $0 <uat|prod>"
    echo ""
    echo "Examples:"
    echo "  $0 uat    - Initialize UAT environment"
    echo "  $0 prod   - Initialize PROD environment"
    exit 1
fi

echo "=========================================="
echo "Initializing Terraform for $ENVIRONMENT"
echo "=========================================="
echo ""

# Check prerequisites
echo "Checking prerequisites..."

if ! command -v terraform &> /dev/null; then
    echo "❌ Terraform is not installed"
    echo "Please install Terraform from https://www.terraform.io/downloads.html"
    exit 1
fi

if ! command -v az &> /dev/null; then
    echo "❌ Azure CLI is not installed"
    echo "Please install Azure CLI from https://learn.microsoft.com/cli/azure/install-azure-cli"
    exit 1
fi

echo "✓ Terraform installed: $(terraform version | head -n 1)"
echo "✓ Azure CLI installed: $(az version | head -n 1)"
echo ""

# Authenticate with Azure
echo "Authenticating with Azure..."
az login --allow-no-subscriptions || {
    echo "❌ Failed to authenticate with Azure"
    exit 1
}

echo "✓ Authenticated with Azure"
echo ""

# Navigate to environment directory
TF_DIR="$SCRIPT_DIR/$ENVIRONMENT/terraform"
cd "$TF_DIR"

echo "Working directory: $(pwd)"
echo ""

# Initialize Terraform
echo "Initializing Terraform..."
echo ""
echo "Before proceeding, ensure you have the following environment variables set:"
echo "  - ARM_ACCESS_KEY or ARM_SAS_TOKEN (for backend access)"
echo "  - Or use 'az login' for interactive authentication"
echo ""

read -p "Press Enter to continue with initialization..."
echo ""

# Initialize without backend first (for local development)
echo "Step 1: Initialize without backend..."
terraform init -backend=false -upgrade

echo ""
echo "Step 2: Validate configuration..."
terraform validate

echo ""
echo "Step 3: Format check..."
terraform fmt -check -recursive . || {
    echo "Note: Some formatting issues found. Run 'terraform fmt -recursive' to fix."
}

echo ""
echo "=========================================="
echo "✓ Initialization complete!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Update terraform.tfvars with your specific values"
echo "2. Run 'terraform plan' to see what will be created"
echo "3. Run 'terraform apply' to deploy the infrastructure"
echo ""
echo "To configure backend for team collaboration:"
echo "  1. Run: ../../../setup-backend.sh $ENVIRONMENT"
echo "  2. Run: terraform init -backend=true"
echo "  3. Confirm migration of state"
echo ""
echo "For CI/CD pipeline:"
echo "  See PIPELINE_SETUP.md for detailed instructions"
echo ""
