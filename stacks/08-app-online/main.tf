module "lz-online" {
  source = "../../modules/app-workload"

  location     = var.location
  region_short = var.region_short
  environment  = var.environment
  instance     = var.instance
  workload     = var.workload

  app_gateway_private_ip     = var.app_gateway_private_ip
  aks_admin_group_object_ids = var.aks_admin_group_object_ids

  vnet_id                           = data.terraform_remote_state.lz-online.outputs.vnet_id
  aks_subnet_id                     = data.terraform_remote_state.lz-online.outputs.subnet_ids["aks"]
  app_gateway_subnet_id             = data.terraform_remote_state.lz-online.outputs.subnet_ids["appgw"]
  app_gateway_privatelink_subnet_id = data.terraform_remote_state.lz-online.outputs.subnet_ids["appgw-pl"]
  shared_acr_id                     = try(data.terraform_remote_state.management.outputs.acr_id, null)

  tags = {
    stack = "08-app-online"
  }
}
