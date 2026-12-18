output "resource_group_name" {
  value = module.identity.resource_group_name
}

output "virtual_network_id" {
  value = module.identity.virtual_network_id
}

output "domain_services_id" {
  value = module.identity.domain_services_id
}

output "entra_ds_dns_ips" {
  value = module.identity.entra_ds_dns_ips
}
