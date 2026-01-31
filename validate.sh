#!/bin/bash

# Terraform Validation and Testing Script
# This script performs validation checks on Terraform configurations

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENVIRONMENTS=("uat" "prod")

echo "=========================================="
echo "Terraform Validation Script"
echo "=========================================="
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}Error: Terraform is not installed${NC}"
    exit 1
fi

TERRAFORM_VERSION=$(terraform version | head -n 1)
echo -e "${GREEN}Using: $TERRAFORM_VERSION${NC}"
echo ""

# Function to validate environment
validate_environment() {
    local env=$1
    local tf_dir="$SCRIPT_DIR/$env/terraform"
    
    echo -e "${YELLOW}Validating $env environment...${NC}"
    
    if [ ! -d "$tf_dir" ]; then
        echo -e "${RED}Error: Directory not found: $tf_dir${NC}"
        return 1
    fi
    
    # Initialize Terraform (without backend)
    echo "  - Initializing Terraform..."
    cd "$tf_dir"
    terraform init -backend=false > /dev/null 2>&1 || {
        echo -e "${RED}    Failed to initialize${NC}"
        return 1
    }
    
    # Validate configuration
    echo "  - Validating configuration..."
    terraform validate > /dev/null 2>&1 || {
        echo -e "${RED}    Validation failed${NC}"
        return 1
    }
    
    # Format check
    echo "  - Checking format..."
    terraform fmt -check -recursive . > /dev/null 2>&1 || {
        echo -e "${YELLOW}    Warning: Code formatting issues found${NC}"
        echo "    Run 'terraform fmt -recursive' to fix"
    }
    
    echo -e "${GREEN}  ✓ $env validation passed${NC}"
    echo ""
    
    cd "$SCRIPT_DIR"
    return 0
}

# Function to validate modules
validate_modules() {
    local modules_dir="$SCRIPT_DIR/modules/aks"
    
    echo -e "${YELLOW}Validating modules...${NC}"
    
    if [ ! -d "$modules_dir" ]; then
        echo -e "${RED}Error: Modules directory not found${NC}"
        return 1
    fi
    
    echo "  - Validating AKS module..."
    cd "$modules_dir"
    terraform init -backend=false > /dev/null 2>&1 || {
        echo -e "${RED}    Failed to initialize${NC}"
        return 1
    }
    
    terraform validate > /dev/null 2>&1 || {
        echo -e "${RED}    Validation failed${NC}"
        return 1
    }
    
    echo -e "${GREEN}  ✓ Modules validation passed${NC}"
    echo ""
    
    cd "$SCRIPT_DIR"
    return 0
}

# Main execution
FAILED=0

# Validate modules first
validate_modules || FAILED=1

# Validate each environment
for env in "${ENVIRONMENTS[@]}"; do
    validate_environment "$env" || FAILED=1
done

echo "=========================================="
if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}All validations passed!${NC}"
    exit 0
else
    echo -e "${RED}Some validations failed!${NC}"
    exit 1
fi
