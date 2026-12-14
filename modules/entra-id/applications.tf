resource "azuread_application" "this" {
  for_each = var.applications

  display_name            = local.application_names[each.key]
  description             = each.value.description
  owners                  = coalesce(each.value.owners, [data.azuread_client_config.current.object_id])
  sign_in_audience        = each.value.sign_in_audience
  prevent_duplicate_names = true
}

resource "azuread_application_federated_identity_credential" "this" {
  for_each = local.federated_identity_credentials

  application_id = azuread_application.this[each.value.application_key].id
  display_name   = each.value.display_name
  description    = each.value.description
  audiences      = each.value.audiences
  issuer         = each.value.issuer
  subject        = each.value.subject
}

resource "azuread_service_principal" "this" {
  for_each = var.applications

  client_id                    = azuread_application.this[each.key].client_id
  app_role_assignment_required = false
  owners                       = coalesce(each.value.owners, [data.azuread_client_config.current.object_id])
}
