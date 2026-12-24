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

variable "virtual_hub_id" {
  type    = string
  default = null
}

variable "private_dns_zone_ids" {
  type    = map(string)
  default = {}
}

variable "resource_guard_id" {
  type    = string
  default = null
}

variable "dns_servers" {
  type    = list(string)
  default = []
}

variable "connect_to_hub" {
  type    = bool
  default = true
}

variable "create_acr_private_endpoint" {
  type    = bool
  default = false
}

variable "shared_acr_id" {
  type    = string
  default = null
}
