resource "azuread_group" "this" {
  for_each = local.security_groups

  display_name            = local.group_names[each.key]
  description             = each.value.description
  owners                  = var.group_owners == null ? [data.azuread_client_config.current.object_id] : var.group_owners
  security_enabled        = true
  mail_enabled            = false
  assignable_to_role      = true
  prevent_duplicate_names = true
}

resource "azuread_directory_role" "this" {
  for_each = local.directory_role_names

  display_name = each.value
}

resource "azuread_directory_role_assignment" "this" {
  for_each = local.directory_role_assignments

  role_id             = azuread_directory_role.this[each.value.role_name].template_id
  principal_object_id = azuread_group.this[each.value.group_key].object_id
}

resource "azuread_group" "b2b_guests" {
  display_name     = "External-Guests"
  description      = "Dynamic security group containing all external guest users"
  owners           = var.group_owners == null ? [data.azuread_client_config.current.object_id] : var.group_owners
  security_enabled = true
  mail_enabled     = false
  types            = ["DynamicMembership"]

  dynamic_membership {
    enabled = true
    rule    = "(user.userType -eq \"Guest\")"
  }
}
