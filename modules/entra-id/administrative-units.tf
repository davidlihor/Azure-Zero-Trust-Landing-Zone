resource "azuread_administrative_unit" "this" {
  for_each = var.administrative_units

  display_name              = each.value.display_name
  description               = each.value.description
  hidden_membership_enabled = each.value.hidden_membership_enabled
}

resource "azuread_administrative_unit_role_member" "this" {
  for_each = local.administrative_unit_role_members

  role_object_id                = azuread_directory_role.this[each.value.role_name].object_id
  administrative_unit_object_id = azuread_administrative_unit.this[each.value.administrative_unit_key].object_id
  member_object_id              = coalesce(each.value.principal_id, azuread_group.this["identity_admins"].object_id)
}
