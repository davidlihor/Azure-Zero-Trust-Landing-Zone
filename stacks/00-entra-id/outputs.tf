output "group_object_ids" {
  description = "Object IDs of the Azure Landing Zone security groups."
  value       = module.entra_id.group_object_ids
}

output "application_object_ids" {
  description = "Object IDs of the created application registrations."
  value       = module.entra_id.application_object_ids
}

output "application_client_ids" {
  description = "Client IDs used by GitHub Actions/CI-CD workloads."
  value       = module.entra_id.application_client_ids
}

output "federated_identity_credential_ids" {
  description = "Credential IDs keyed by application/credential logical name."
  value       = module.entra_id.federated_identity_credential_ids
}

output "named_location_object_ids" {
  description = "Named location object IDs, prefixed by ip/ or country/."
  value       = module.entra_id.named_location_object_ids
}

output "conditional_access_policy_ids" {
  description = "IDs of the report-only-by-default Conditional Access policies."
  value       = module.entra_id.conditional_access_policy_ids
}

output "administrative_unit_object_ids" {
  description = "Object IDs of the created Administrative Units."
  value       = module.entra_id.administrative_unit_object_ids
}

output "administrative_unit_role_member_ids" {
  description = "IDs of the Administrative Unit-scoped role assignments for identity_admins."
  value       = module.entra_id.administrative_unit_role_member_ids
}

output "group_role_management_policy_ids" {
  description = "IDs of the privileged group role management policies."
  value       = module.entra_id.group_role_management_policy_ids
}

output "pim_eligibility_schedule_ids" {
  description = "Target schedule IDs of the privileged access group eligibility assignments."
  value       = module.entra_id.pim_eligibility_schedule_ids
}

output "b2b_access_package_urls" {
  description = "Direct MyAccess self-service portal URLs for B2B partners"
  value       = module.entra_id.b2b_access_package_urls
}
