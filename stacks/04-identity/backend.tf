terraform {
  required_version = ">= 1.17.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.15"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate-prod-gwc-001"
    storage_account_name = "sttfstatealzgwc001"
    container_name       = "tfstate"
    key                  = "04-identity.tfstate"
    use_azuread_auth     = true
  }
}
