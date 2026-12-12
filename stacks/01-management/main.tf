module "management" {
  source   = "../../modules/management"
  location = "germanywestcentral"

  workload             = "mgmt"
  environment          = "prod"
  region_short         = "gwc"
  instance             = "001"
  retention_days       = 30
  virtual_hub_id       = try(data.terraform_remote_state.connectivity.outputs.virtual_hub_id, null)
  private_dns_zone_ids = try(data.terraform_remote_state.connectivity.outputs.private_dns_zone_ids, {})
  address_space        = var.address_space
  subnets              = var.subnets

  tags = {
    managed_by = "terraform"
    stack      = "01-management"
  }
}
