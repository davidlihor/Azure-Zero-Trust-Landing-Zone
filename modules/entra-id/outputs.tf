output "group_object_ids" {
  description = "Object IDs of the Azure Landing Zone security groups."
  value = {
    for key, group in azuread_group.this : key => group.object_id
  }
}

output "application_object_ids" {
  description = "Object IDs of the created application registrations."
  value = {
    for key, application in azuread_application.this : key => application.object_id
  }
}

output "application_client_ids" {
  description = "Client IDs used by GitHub Actions/CI-CD workloads."
  value = {
    for key, application in azuread_application.this : key => application.client_id
  }
}

output "federated_identity_credential_ids" {
  description = "Credential IDs keyed by application/credential logical name."
  value = {
    for key, credential in azuread_application_federated_identity_credential.this : key => credential.credential_id
  }
}

output "named_location_object_ids" {
  description = "Named location object IDs, prefixed by ip/ or country/."
  value = merge(
    {
      for key, location in azuread_named_location.trusted_ip : "ip/${key}" => location.object_id
    },
    {
      for key, location in azuread_named_location.allowed_country : "country/${key}" => location.object_id
    }
  )
}

output "conditional_access_policy_ids" {
  description = "IDs of the report-only-by-default Conditional Access policies."
  value = {
    block_legacy_auth = azuread_conditional_access_policy.block_legacy_auth.id
    privileged_mfa    = azuread_conditional_access_policy.privileged_mfa.id
  }
}

output "administrative_unit_object_ids" {
  description = "Object IDs of the created Administrative Units."
  value = {
    for key, administrative_unit in azuread_administrative_unit.this : key => administrative_unit.object_id
  }
}

output "administrative_unit_role_member_ids" {
  description = "IDs of the Administrative Unit-scoped role assignments for identity_admins."
  value = {
    for key, role_member in azuread_administrative_unit_role_member.this : key => role_member.id
  }
}

output "group_role_management_policy_ids" {
  description = "IDs of the privileged group role management policies."
  value = {
    for key, policy in azuread_group_role_management_policy.this : key => policy.id
  }
}

output "pim_eligibility_schedule_ids" {
  description = "Target schedule IDs of the privileged access group eligibility assignments."
  value = {
    for key, schedule in azuread_privileged_access_group_eligibility_schedule.this : key => schedule.id
  }
}

output "b2b_access_package_urls" {
  description = "Direct MyAccess self-service portal URLs to share with external partners"
  value = {
    for k, ap in azuread_access_package.b2b :
    k => "https://myaccess.microsoft.com/@${data.azuread_client_config.current.tenant_id}#/access-packages/${ap.id}"
  }
}
