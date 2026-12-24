module "identity" {
  source = "../../modules/identity"

  location             = var.location
  region_short         = var.region_short
  environment          = var.environment
  instance             = var.instance
  workload             = var.workload
  address_space        = var.address_space
  subnets              = var.subnets
  entra_ds_domain_name = var.entra_ds_domain_name
  entra_ds_sku         = var.entra_ds_sku
  virtual_hub_id       = try(data.terraform_remote_state.connectivity.outputs.virtual_hub_id, null)

  tags = {
    managed_by = "terraform"
    stack      = "04-identity"
  }
}
