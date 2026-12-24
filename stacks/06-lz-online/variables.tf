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

variable "management_tfstate_key" {
  type    = string
  default = "01-management.tfstate"
}

variable "dns_servers" {
  type    = list(string)
  default = []
}

variable "connect_to_hub" {
  type    = bool
  default = false
}

variable "create_acr_private_endpoint" {
  type    = bool
  default = true
}
