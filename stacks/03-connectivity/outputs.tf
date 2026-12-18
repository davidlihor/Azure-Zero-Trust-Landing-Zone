output "private_dns_zone_ids" {
  value = module.connectivity.private_dns_zone_ids
}

output "virtual_hub_id" {
  value = module.connectivity.virtual_hub_id
}

output "dns_inbound_ip" {
  value = module.connectivity.dns_inbound_ip
}

output "dns_forwarding_ruleset_id" {
  value = module.connectivity.dns_forwarding_ruleset_id
}

output "dns_vnet_id" {
  value = module.connectivity.dns_vnet_id
}
