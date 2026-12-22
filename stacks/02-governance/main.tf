module "governance" {
  source = "../../modules/governance"

  location                                  = var.location
  region_short                              = var.region_short
  environment                               = var.environment
  instance                                  = var.instance
  workload                                  = var.workload
  org_prefix                                = var.org_prefix
  subscriptions                             = var.subscriptions
  allowed_locations                         = var.allowed_locations
  group_object_ids                          = try(data.terraform_remote_state.entra_id.outputs.group_object_ids, {})
  log_analytics_workspace_id                = try(data.terraform_remote_state.management.outputs.log_analytics_workspace_id, null)
  uami_policy_remediation_id                = try(data.terraform_remote_state.management.outputs.uami_policy_remediation_id, null)
  uami_policy_remediation_principal_id      = try(data.terraform_remote_state.management.outputs.uami_policy_remediation_principal_id, null)
  dcr_linux_id                              = try(data.terraform_remote_state.management.outputs.dcr_linux_id, null)
  dcr_windows_id                            = try(data.terraform_remote_state.management.outputs.dcr_windows_id, null)
  dce_id                                    = try(data.terraform_remote_state.management.outputs.dce_id, null)
  defender_storage_malware_scanning         = var.defender_storage_malware_scanning
  defender_storage_sensitive_data_discovery = var.defender_storage_sensitive_data_discovery

  tags = {
    managed_by = "terraform"
    stack      = "02-governance"
  }
}
