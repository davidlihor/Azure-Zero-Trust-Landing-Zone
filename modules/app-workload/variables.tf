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

variable "app_gateway_subnet_id" {
  type    = string
  default = null
}

variable "app_gateway_privatelink_subnet_id" {
  type    = string
  default = null
}

variable "app_gateway_private_ip" {
  type    = string
  default = null
}

variable "shared_acr_id" {
  type = string
}

variable "aks_subnet_id" {
  type = string
}

variable "aks_admin_group_object_ids" {
  type    = list(string)
  default = []
}

variable "vnet_id" {
  type = string
}
