output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "virtual_network_id" {
  value = module.spoke_vnet.resource_id
}

output "virtual_network_name" {
  value = module.spoke_vnet.name
}

output "subnet_ids" {
  value = { for k, v in module.spoke_vnet.subnets : k => v.resource_id }
}

output "vnet_id" {
  value = module.spoke_vnet.resource_id
}
