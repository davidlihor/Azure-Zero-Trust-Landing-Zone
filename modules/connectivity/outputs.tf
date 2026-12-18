output "resource_group_name" {
  value = azurerm_resource_group.connectivity.name
}

output "virtual_wan_id" {
  value = azurerm_virtual_wan.this.id
}

output "virtual_hub_id" {
  value = azurerm_virtual_hub.this.id
}

output "firewall_private_ip" {
  value = azurerm_firewall.this.virtual_hub[0].private_ip_address
}

output "private_dns_zone_ids" {
  value = { for k, v in azurerm_private_dns_zone.this : k => v.id }
}

output "dns_inbound_ip" {
  value = azurerm_private_dns_resolver_inbound_endpoint.this.ip_configurations[0].private_ip_address
}

output "dns_forwarding_ruleset_id" {
  value = azurerm_private_dns_resolver_dns_forwarding_ruleset.this.id
}

output "dns_vnet_id" {
  value = module.dns_vnet.resource_id
}
