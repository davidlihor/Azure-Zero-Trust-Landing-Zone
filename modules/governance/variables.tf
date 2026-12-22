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

variable "log_analytics_workspace_id" {
  type = string
}

variable "uami_policy_remediation_id" {
  type = string
}

variable "uami_policy_remediation_principal_id" {
  type = string
}

variable "dcr_linux_id" {
  type = string
}

variable "dcr_windows_id" {
  type = string
}

variable "dce_id" {
  type = string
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

variable "group_object_ids" {
  description = "Object IDs of the Azure Landing Zone security groups."
  type        = map(string)
  default     = {}
}
