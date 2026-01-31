terraform {
  required_version = ">= 1.3"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.80.0"
    }
  }

  # Configure backend with Azure Storage Account
  # Backend configuration should be initialized via -backend-config flag in pipeline
  # Example: terraform init -backend-config="resource_group_name=..." -backend-config="storage_account_name=..." etc.
  backend "azurerm" {}
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = false
    }
    virtual_machine {
      graceful_shutdown = true
    }
  }

  skip_provider_registration = false
}
