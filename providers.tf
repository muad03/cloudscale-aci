terraform {
  required_version = ">= 1.3"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # The state file is kept in Azure Storage, not on a laptop,
  # so the laptop and GitHub Actions share the same state.
  backend "azurerm" {
    resource_group_name  = "muad-aladl-tfstate-rg"
    storage_account_name = "tfstatemuad3719"
    container_name       = "tfstate-project2"
    key                  = "project2.tfstate"
  }
}

provider "azurerm" {
  features {}

  # GitHub's identity may only change our resource group, so it is
  # not allowed to register services for the whole subscription.
  skip_provider_registration = true
}
