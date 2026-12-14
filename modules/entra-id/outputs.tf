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
