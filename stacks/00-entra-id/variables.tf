variable "tenant_id" {
  description = "Entra tenant ID. When null, the provider uses ARM_TENANT_ID or the current Azure CLI tenant."
  type        = string
  default     = null
}

variable "workload" {
  type    = string
  default = "entra"
}

variable "environment" {
  type = string
}

variable "region_short" {
  type = string
}

variable "instance" {
  type = string
}

variable "org_prefix" {
  type = string
}

variable "group_owners" {
  description = "Object IDs owning every security group. Defaults to the principal running Terraform."
  type        = list(string)
  default     = null
}

variable "directory_role_assignments" {
  description = "Entra directory role display names assigned to each security group."
  type        = map(set(string))
  default = {
    platform_admins     = ["Global Reader"]
    connectivity_admins = []
    security_admins     = ["Security Administrator"]
    identity_admins     = []
  }

  validation {
    condition = alltrue([
      for group_key in keys(var.directory_role_assignments) : contains(
        ["platform_admins", "connectivity_admins", "security_admins", "identity_admins"],
        group_key
      )
    ])
    error_message = "Group keys must be platform_admins, connectivity_admins, security_admins or identity_admins."
  }
}

variable "privileged_role_names" {
  description = "Directory role display names included in the privileged-role MFA policy."
  type        = set(string)
  default = [
    "Global Administrator",
    "Privileged Role Administrator",
    "Security Administrator",
    "User Administrator",
  ]

  validation {
    condition     = length(var.privileged_role_names) > 0
    error_message = "At least one privileged directory role must be specified."
  }
}

variable "conditional_access_state" {
  description = "State applied to both Conditional Access policies."
  type        = string
  default     = "enabledForReportingButNotEnforced"

  validation {
    condition = contains(
      ["enabled", "enabledForReportingButNotEnforced", "disabled"],
      var.conditional_access_state
    )
    error_message = "Must be enabled, enabledForReportingButNotEnforced or disabled."
  }
}

variable "excluded_groups" {
  description = "Group object IDs excluded from both Conditional Access policies, including Break-Glass groups."
  type        = set(string)
  default     = []
}

variable "excluded_users" {
  description = "User object IDs excluded from both Conditional Access policies, including Break-Glass accounts."
  type        = set(string)
  default     = []
}

variable "trusted_ip_locations" {
  description = "Trusted IP named locations, keyed by a stable logical name."
  type = map(object({
    display_name = optional(string)
    ip_ranges    = set(string)
    trusted      = optional(bool, true)
  }))
  default = {}
}

variable "allowed_country_locations" {
  description = "Country-based named locations containing allowed ISO 3166-1 alpha-2 country/region codes."
  type = map(object({
    display_name                          = optional(string)
    countries_and_regions                 = set(string)
    country_lookup_method                 = optional(string, "clientIpAddress")
    include_unknown_countries_and_regions = optional(bool, false)
  }))
  default = {}
}

variable "applications" {
  description = "Application registrations and their GitHub Actions/CI-CD federated identity credentials."
  type = map(object({
    display_name     = optional(string)
    description      = optional(string)
    owners           = optional(list(string))
    sign_in_audience = optional(string, "AzureADMyOrg")
    federated_identity_credentials = optional(map(object({
      display_name = string
      description  = optional(string)
      audiences    = optional(list(string), ["api://AzureADTokenExchange"])
      issuer       = optional(string, "https://token.actions.githubusercontent.com")
      subject      = string
    })), {})
  }))
  default = {}
}

variable "administrative_units" {
  description = "Administrative Units with identity_admins delegated to the specified directory role at AU scope."
  type = map(object({
    display_name              = string
    description               = optional(string)
    hidden_membership_enabled = optional(bool, false)
    role_name                 = optional(string, "User Administrator")
    principal_id              = optional(string, null)
  }))
  default = {}
}

variable "pim_policies" {
  description = "PIM activation policy configuration per security group key."
  type = map(object({
    duration  = optional(string, "PT4H")
    approvers = list(object({
      object_id = string
      type      = optional(string, "singleUser")
    }))
  }))
  default = {}

  validation {
    condition = alltrue([
      for group_key in keys(var.pim_policies) : contains(
        ["platform_admins", "connectivity_admins", "security_admins", "identity_admins"],
        group_key
      )
    ])
    error_message = "Group keys must be platform_admins, connectivity_admins, security_admins or identity_admins."
  }

  validation {
    condition = alltrue([
      for policy in values(var.pim_policies) : length(policy.approvers) > 0
    ])
    error_message = "Each PIM-enabled group must have at least one approver."
  }

  validation {
    condition = alltrue([
      for policy in values(var.pim_policies) : can(regex("^PT([1-9]|[1-5][0-9])M$|^PT([1-9]|1[0-9]|2[0-4])H$", policy.duration))
    ])
    error_message = "Duration must be a valid ISO 8601 duration between PT1M and PT24H (e.g. PT30M, PT2H, PT4H)."
  }
}

variable "pim_eligible_members" {
  description = "Principals eligible for PIM-enabled groups, keyed by a stable logical name."
  type = map(object({
    principal_id = string
    group_key    = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for member in values(var.pim_eligible_members) : contains(keys(var.pim_policies), member.group_key)
    ])
    error_message = "Each member group_key must exist in pim_policies."
  }
}

variable "entra_pim_eligible_members" {
  description = "Principals permanently eligible for Entra directory roles, keyed by a stable logical name."
  type = map(object({
    principal_id = string
    role_name    = string
  }))
  default = {}

  validation {
    condition = alltrue([
      for member in values(var.entra_pim_eligible_members) : contains(
        ["Global Administrator", "Privileged Role Administrator"],
        member.role_name
      )
    ])
    error_message = "Direct Entra PIM roles should be restricted to Global Administrator or Privileged Role Administrator."
  }
}

variable "b2b_access_packages" {
  description = "Configuration for B2B Access Packages with approval workflows and periodic Access Reviews"
  type = map(object({
    display_name                    = string
    description                     = string
    group_keys                      = list(string)
    access_type                     = optional(string, "Member")
    duration_in_days                = optional(number, 30)
    scope_type                      = optional(string, "AllExternalSubjects")
    approver_type                   = optional(string, "singleUser")
    approver_object_id              = string
    approval_timeout                = optional(number, 7)
    alternative_approver_type       = optional(string, "groupMembers")
    alternative_approver_object_id  = optional(string, null)
    alternative_approval_after_days = optional(number, 3)
    reviewer_type                   = optional(string, "singleUser")
    reviewer_object_id              = string
    review_frequency                = optional(string, "monthly")
    review_duration                 = optional(number, 7)
  }))
  default = {}
}
