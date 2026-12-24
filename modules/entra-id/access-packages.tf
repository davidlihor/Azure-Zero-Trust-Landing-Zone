resource "azuread_access_package_catalog" "b2b" {
  count = length(var.b2b_access_packages) > 0 ? 1 : 0

  display_name = "${local.name_suffix}-cat-b2b-partners"
  description  = "Enterprise catalog for resources and groups assigned to B2B external partners"
}

resource "azuread_access_package_resource_catalog_association" "b2b_groups" {
  for_each = local.b2b_catalog_groups

  catalog_id             = azuread_access_package_catalog.b2b[0].id
  resource_origin_id     = azuread_group.this[each.value].object_id
  resource_origin_system = "AadGroup"
}

resource "azuread_access_package" "b2b" {
  for_each = var.b2b_access_packages

  catalog_id   = azuread_access_package_catalog.b2b[0].id
  display_name = "${local.name_suffix}-ap-${each.value.display_name}"
  description  = each.value.description
}

resource "azuread_access_package_resource_package_association" "b2b" {
  for_each = local.b2b_package_group_links

  access_package_id               = azuread_access_package.b2b[each.value.pkg_key].id
  catalog_resource_association_id = azuread_access_package_resource_catalog_association.b2b_groups[each.value.grp_key].id
  access_type                     = each.value.access_type

  depends_on = [azuread_group_role_management_policy.this]
}

resource "azuread_access_package_assignment_policy" "b2b" {
  for_each = var.b2b_access_packages

  access_package_id = azuread_access_package.b2b[each.key].id
  display_name      = "Policy - ${each.value.display_name}"
  description       = "B2B policy with automatic expiration, approval workflow, and periodic Access Review"
  duration_in_days  = each.value.duration_in_days

  requestor_settings {
    requests_accepted = true
    scope_type        = each.value.scope_type
  }

  approval_settings {
    approval_required                = true
    requestor_justification_required = true

    approval_stage {
      approval_timeout_in_days            = each.value.approval_timeout
      approver_justification_required     = true
      alternative_approval_enabled        = each.value.alternative_approver_object_id != null
      enable_alternative_approval_in_days = each.value.alternative_approver_object_id != null ? each.value.alternative_approval_after_days : 0

      primary_approver {
        subject_type = each.value.approver_type
        object_id    = each.value.approver_object_id
      }

      dynamic "alternative_approver" {
        for_each = each.value.alternative_approver_object_id != null ? [1] : []
        content {
          subject_type = each.value.alternative_approver_type
          object_id    = each.value.alternative_approver_object_id
        }
      }
    }
  }

  assignment_review_settings {
    enabled                        = true
    review_frequency               = each.value.review_frequency
    duration_in_days               = each.value.review_duration
    review_type                    = "Reviewers"
    access_review_timeout_behavior = "removeAccess"

    reviewer {
      subject_type = each.value.reviewer_type
      object_id    = each.value.reviewer_object_id
    }
  }
}
