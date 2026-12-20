variable "subscription_id" {
  type        = string
  description = "The Azure subscription ID used to deploy the management stack resources."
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

variable "connectivity_tfstate_key" {
  type    = string
  default = "03-connectivity.tfstate"
}

variable "break_glass_user_ids" {
  type    = set(string)
  default = []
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
