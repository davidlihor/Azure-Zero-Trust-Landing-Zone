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

variable "lz_online_tfstate_key" {
  type    = string
  default = "06-lz-online.tfstate"
}

variable "management_tfstate_key" {
  type    = string
  default = "01-management.tfstate"
}

variable "aks_admin_group_object_ids" {
  type    = list(string)
  default = []
}

variable "app_gateway_private_ip" {
  type = string
}
