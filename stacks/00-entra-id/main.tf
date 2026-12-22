module "entra_id" {
  source = "../../modules/entra-id"

  workload                   = var.workload
  environment                = var.environment
  region_short               = var.region_short
  instance                   = var.instance
  org_prefix                 = var.org_prefix
  group_owners               = var.group_owners
  directory_role_assignments = var.directory_role_assignments
  privileged_role_names      = var.privileged_role_names
  conditional_access_state   = var.conditional_access_state
  excluded_groups            = var.excluded_groups
  excluded_users             = var.excluded_users
  trusted_ip_locations       = var.trusted_ip_locations
  allowed_country_locations  = var.allowed_country_locations
  applications               = var.applications
  administrative_units       = var.administrative_units
  pim_policies               = var.pim_policies
  pim_eligible_members       = var.pim_eligible_members
  entra_pim_eligible_members = var.entra_pim_eligible_members
  b2b_access_packages        = var.b2b_access_packages

  tags = {
    managed_by = "terraform"
    stack      = "00-entra-id"
  }
}
