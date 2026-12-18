output "resource_group_name" {
  value = azurerm_resource_group.identity.name
}

output "entra_ds_dns_ips" {
  value = azurerm_active_directory_domain_service.this.initial_replica_set[0].domain_controller_ip_addresses
}

output "domain_services_id" {
  value = azurerm_active_directory_domain_service.this.resource_id
}

output "virtual_network_id" {
  value = module.spoke_vnet.resource_id
}