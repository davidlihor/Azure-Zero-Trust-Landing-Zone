module "connectivity" {
  source = "../../modules/connectivity"

  location                  = var.location
  region_short              = var.region_short
  environment               = var.environment
  instance                  = var.instance
  workload                  = var.workload
  firewall_sku_tier         = var.firewall_sku_tier
  hub_address_prefix        = var.hub_address_prefix
  tls_certificate_secret_id = var.tls_certificate_secret_id
  private_dns_zones         = var.private_dns_zones
  dns_vnet_address_space    = var.dns_vnet_address_space
  entra_ds_domain_name      = var.entra_ds_domain_name
  entra_ds_dns_ips          = try(data.terraform_remote_state.identity.outputs.entra_ds_dns_ips, [])
  app_gateway_id            = try(data.terraform_remote_state.app_online.outputs.app_gateway_id, null)
  app_gateway_private_ip    = try(data.terraform_remote_state.app_online.outputs.app_gateway_private_ip, null)
  app_gateway_location      = try(data.terraform_remote_state.app_online.outputs.app_gateway_location, null)

  tags = {
    managed_by = "terraform"
    stack      = "03-connectivity"
  }
}
