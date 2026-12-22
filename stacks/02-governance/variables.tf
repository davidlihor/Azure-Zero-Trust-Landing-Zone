variable "subscription_id" {
  type        = string
  description = "The Azure subscription ID used to deploy the management stack resources."
}

variable "location" {
  type = string
}

variable "region_short" {
  type = string
}

variable "environment" {
  type = string
}

variable "instance" {
  type = string
}

variable "workload" {
  type    = string
  default = "gov"
}

variable "org_prefix" {
  type = string
}

variable "subscriptions" {
  type = object({
    management   = optional(string)
    connectivity = optional(string)
    identity     = optional(string)
    lz_corp      = optional(string)
    lz_online    = optional(string)
    sandbox      = optional(string)
  })
  default = {}
}

variable "allowed_locations" {
  description = "Allowed Azure regions in organization"
  type        = list(string)
  default     = ["germanywestcentral", "westeurope"]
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

variable "entra_id_tfstate_key" {
  type    = string
  default = "00-entra-id.tfstate"
}

variable "management_tfstate_key" {
  type    = string
  default = "01-management.tfstate"
}

variable "defender_storage_malware_scanning" {
  description = "Enable on-upload malware scanning for Defender for Storage."
  type        = bool
  default     = true
}

variable "defender_storage_sensitive_data_discovery" {
  description = "Enable sensitive data threat detection for Defender for Storage."
  type        = bool
  default     = true
}
