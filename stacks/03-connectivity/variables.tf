variable "subscription_id" {
  type        = string
  description = "The Azure subscription ID used to deploy the management stack resources."
}

variable "location" {
  type = string
}

variable "workload" {
  type = string
}

variable "environment" {
  type = string
}

variable "region_short" {
  type = string
}

variable "instance" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "firewall_sku_tier" {
  type = string
}

variable "hub_address_prefix" {
  type = string
}

variable "tls_certificate_secret_id" {
  type    = string
  default = null
}

variable "tfstate_resource_group_name" {
  type = string
}

variable "tfstate_storage_account_name" {
  type = string
}

variable "tfstate_container_name" {
  type    = string
  default = "tfstate"
}

variable "identity_tfstate_key" {
  type    = string
  default = "04-identity.tfstate"
}

variable "app_online_tfstate_key" {
  type    = string
  default = "08-app-online.tfstate"
}

variable "private_dns_zones" {
  type = set(string)
  default = [
    "privatelink.vaultcore.azure.net",
    "privatelink.blob.core.windows.net",
    "privatelink.monitor.azure.com",
    "privatelink.oms.opinsights.azure.com",
    "privatelink.ods.opinsights.azure.com",
    "privatelink.agentsvc.azure-automation.net",
    "privatelink.azurecr.io"
  ]
}

variable "dns_vnet_address_space" {
  type = list(string)
}

variable "entra_ds_domain_name" {
  type    = string
  default = ""
}

variable "entra_ds_dns_ips" {
  type    = list(string)
  default = []
}
