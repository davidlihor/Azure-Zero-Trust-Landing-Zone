module "naming" {
  source  = "Azure/naming/azurerm"
  version = "~> 0.4"

  suffix = [var.workload, var.environment, var.region_short, var.instance]
}

locals {
  name_suffix = "${var.workload}-${var.environment}-${var.region_short}-${var.instance}"

  group_names = {
    platform_admins     = "Platform-Admins"
    connectivity_admins = "Connectivity-Admins"
    security_admins     = "Security-Admins"
    identity_admins     = "Identity-Admins"
  }

  conditional_access_policy_names = {
    block_legacy_auth                = "CA-${upper(var.org_prefix)}-Block-Legacy-Auth"
    privileged_mfa                   = "CA-${upper(var.org_prefix)}-Require-MFA-Privileged-Roles"
    block_untrusted_countries_admins = "CA-${upper(var.org_prefix)}-Block-Untrusted-Countries-Admins"
  }

  application_names = {
    for key, application in var.applications : key => coalesce(
      application.display_name,
      "app-${var.org_prefix}-${key}-${local.name_suffix}"
    )
  }

  trusted_ip_location_names = {
    for key, location in var.trusted_ip_locations : key => coalesce(
      location.display_name,
      "nl-${var.org_prefix}-ip-${key}-${local.name_suffix}"
    )
  }

  allowed_country_location_names = {
    for key, location in var.allowed_country_locations : key => coalesce(
      location.display_name,
      "nl-${var.org_prefix}-countries-${key}-${local.name_suffix}"
    )
  }
}
