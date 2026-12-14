terraform {
  required_version = ">= 1.17.0"

  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-tfstate-prod-gwc-001"
    storage_account_name = "sttfstatealzgwc001"
    container_name       = "tfstate"
    key                  = "00-entra-id.tfstate"
    use_azuread_auth     = true
  }
}
