module "management" {
  source   = "../../modules/management"
  location = "germanywestcentral"

  workload              = "mgmt"
  environment           = "prod"
  region_short          = "gwc"
  instance              = "001"
  retention_days        = 30
  virtual_hub_id        = try(data.terraform_remote_state.connectivity.outputs.virtual_hub_id, null)
  private_dns_zone_ids  = try(data.terraform_remote_state.connectivity.outputs.private_dns_zone_ids, {})
  dns_servers           = try([data.terraform_remote_state.connectivity.outputs.dns_inbound_ip], [])
  address_space         = var.address_space
  subnets               = var.subnets
  break_glass_user_ids  = var.break_glass_user_ids
  soar_sender_email     = var.soar_sender_email
  soar_recipient_emails = var.soar_recipient_emails

  tags = {
    managed_by = "terraform"
    stack      = "01-management"
  }
}
