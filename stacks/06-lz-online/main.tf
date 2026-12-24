module "lz-online" {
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
  shared_acr_id               = try(data.terraform_remote_state.management.outputs.acr_id, null)
  resource_guard_id           = try(data.terraform_remote_state.management.outputs.resource_guard_id, null)

  tags = {
    stack = "06-lz-online"
  }
}
