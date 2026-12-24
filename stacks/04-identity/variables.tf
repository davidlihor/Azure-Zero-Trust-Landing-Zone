variable "subscription_id" {
  type        = string
  description = "The Azure subscription ID used to deploy the identity stack resources."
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
  type    = string
  default = null
}

variable "entra_ds_domain_name" {
  type = string
}

variable "entra_ds_sku" {
  type = string
}
