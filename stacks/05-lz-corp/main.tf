module "lz-corp" {
  source = "../../modules/workload-lz"

  location                    = var.location
  region_short                = var.region_short
  environment                 = var.environment
  instance                    = var.instance
  workload                    = var.workload
  address_space               = var.address_space
  subnets                     = var.subnets
  connect_to_hub              = var.connect_to_hub
  create_acr_private_endpoint = var.create_acr_private_endpoint
  virtual_hub_id              = try(data.terraform_remote_state.connectivity.outputs.virtual_hub_id, null)
  private_dns_zone_ids        = try(data.terraform_remote_state.connectivity.outputs.private_dns_zone_ids, {})
  dns_servers                 = try([data.terraform_remote_state.connectivity.outputs.dns_inbound_ip], [])
  resource_guard_id           = try(data.terraform_remote_state.management.outputs.resource_guard_id, null)

  tags = {
    stack = "05-lz-corp"
  }
}
