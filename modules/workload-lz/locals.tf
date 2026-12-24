locals {
  common_tags = merge(
    {
      environment = var.environment
      workload    = var.workload
      managed_by  = "terraform"
    },
    var.tags
  )

  enable_vhub_conn            = var.virtual_hub_id != null && var.virtual_hub_id != "" && var.connect_to_hub
  create_acr_private_endpoint = var.shared_acr_id != null && var.shared_acr_id != "" && var.create_acr_private_endpoint
}
