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

variable "retention_days" {
  type = number
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "sentinel_customer_managed_key_enabled" {
  type    = bool
  default = false
}

variable "address_space" {
  type = list(string)
}

variable "subnets" {
  type = map(object({
    address_prefixes = list(string)
  }))
  default = {}
}

variable "virtual_hub_id" {
  type = string
}

variable "private_dns_zone_ids" {
  type    = map(string)
  default = {}
}

variable "break_glass_user_ids" {
  type        = set(string)
  nullable    = false
  default     = []
}

variable "dns_servers" {
  type    = list(string)
  default = []
}

variable "soar_sender_email" {
  type        = string
  description = "Shared Mailbox address used by the SOAR Logic App to send alerts via Microsoft Graph."
}

variable "soar_recipient_email" {
  type        = string
  description = "Mail-enabled security group or distribution list receiving critical SOC alerts."
}
