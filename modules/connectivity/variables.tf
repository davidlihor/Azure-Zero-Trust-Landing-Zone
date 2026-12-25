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
  type    = string
  default = "10.0.0.0/23"
}

variable "idps_mode" {
  type    = string
  default = "Alert"

  validation {
    condition     = contains(["Off", "Alert", "Deny"], var.idps_mode)
    error_message = "IDPS mode value must be: Off, Alert or Deny."
  }
}

variable "threat_intelligence_mode" {
  type    = string
  default = "Alert"

  validation {
    condition     = contains(["Off", "Alert", "Deny"], var.threat_intelligence_mode)
    error_message = "Threat intelligence mode value must be: Off, Alert or Deny."
  }
}

variable "tls_certificate_secret_id" {
  type    = string
  default = null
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

variable "app_gateway_id" {
  type    = string
  default = null
}

variable "app_gateway_private_ip" {
  type    = string
  default = null
}

variable "app_gateway_location" {
  type    = string
  default = null
}
