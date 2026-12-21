resource "azuread_conditional_access_policy" "block_legacy_auth" {
  display_name = local.conditional_access_policy_names.block_legacy_auth
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["exchangeActiveSync", "other"]

    applications {
      included_applications = ["All"]
    }

    users {
      included_users  = ["All"]
      excluded_groups = var.excluded_groups
      excluded_users  = var.excluded_users
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["block"]
  }

  lifecycle {
    precondition {
      condition = (
        var.conditional_access_state != "enabled" ||
        (length(var.excluded_users) + length(var.excluded_groups)) > 0
      )
      error_message = "Cannot set conditional_access_state to 'enabled' without at least one Break-Glass account or group in excluded_users/excluded_groups."
    }
  }
}

resource "azuread_conditional_access_policy" "privileged_mfa" {
  display_name = local.conditional_access_policy_names.privileged_mfa
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["all"]

    applications {
      included_applications = ["All"]
    }

    users {
      included_roles = [
        for role_name in var.privileged_role_names : azuread_directory_role.this[role_name].template_id
      ]
      excluded_groups = var.excluded_groups
      excluded_users  = var.excluded_users
    }
  }

  grant_controls {
    operator                           = "OR"
    authentication_strength_policy_id = data.azuread_authentication_strength_policy.mfa.id
  }

  lifecycle {
    precondition {
      condition = (
        var.conditional_access_state != "enabled" ||
        (length(var.excluded_users) + length(var.excluded_groups)) > 0
      )
      error_message = "Cannot set conditional_access_state to 'enabled' without at least one Break-Glass account or group in excluded_users/excluded_groups."
    }
  }
}

resource "azuread_conditional_access_policy" "block_untrusted_countries_admins" {
  count = (length(var.allowed_country_locations) + length(var.trusted_ip_locations)) > 0 ? 1 : 0

  display_name = local.conditional_access_policy_names.block_untrusted_countries_admins
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["all"]

    applications {
      included_applications = ["All"]
    }

    locations {
      included_locations = ["All"]
      excluded_locations = concat(
        [for loc in azuread_named_location.allowed_country : loc.object_id],
        [for loc in azuread_named_location.trusted_ip : loc.object_id]
      )
    }

    users {
      included_roles = [
        for role_name in var.privileged_role_names : azuread_directory_role.this[role_name].template_id
      ]
      excluded_groups = var.excluded_groups
      excluded_users  = var.excluded_users
    }
  }

  grant_controls {
    operator          = "OR"
    built_in_controls = ["block"]
  }

  lifecycle {
    precondition {
      condition = (
        var.conditional_access_state != "enabled" ||
        (
          (length(var.excluded_users) + length(var.excluded_groups)) > 0 &&
          (length(var.allowed_country_locations) + length(var.trusted_ip_locations)) > 0
        )
      )
      error_message = "Cannot set conditional_access_state to 'enabled' without at least one Break-Glass account/group in excluded_users/excluded_groups and at least one approved named location."
    }
  }
}

resource "azuread_conditional_access_policy" "sign_in_risk" {
  display_name = "CA - Require MFA for Medium and High Sign-in Risk"
  state        = var.conditional_access_state

  conditions {
    client_app_types    = ["all"]
    sign_in_risk_levels = ["medium", "high"]

    applications {
      included_applications = ["All"]
    }

    users {
      included_users  = ["All"]
      excluded_groups = var.excluded_groups
      excluded_users  = var.excluded_users
    }
  }

  grant_controls {
    operator                           = "OR"
    authentication_strength_policy_id = data.azuread_authentication_strength_policy.mfa.id
  }

  session_controls {
    sign_in_frequency        = 1
    sign_in_frequency_period = "hours"
  }

  lifecycle {
    precondition {
      condition = (
        var.conditional_access_state != "enabled" ||
        (length(var.excluded_users) + length(var.excluded_groups)) > 0
      )
      error_message = "Cannot set conditional_access_state to 'enabled' without at least one Break-Glass account or group in excluded_users/excluded_groups."
    }
  }
}

resource "azuread_conditional_access_policy" "user_risk" {
  display_name = "CA - Require Password Change for High User Risk"
  state        = var.conditional_access_state

  conditions {
    client_app_types = ["all"]
    user_risk_levels = ["high"]

    applications {
      included_applications = ["All"]
    }

    users {
      included_users  = ["All"]
      excluded_groups = var.excluded_groups
      excluded_users  = var.excluded_users
    }
  }

  grant_controls {
    operator          = "AND"
    built_in_controls = ["mfa", "passwordChange"]
  }

  session_controls {
    sign_in_frequency_interval = "everyTime"
  }

  lifecycle {
    precondition {
      condition = (
        var.conditional_access_state != "enabled" ||
        (length(var.excluded_users) + length(var.excluded_groups)) > 0
      )
      error_message = "Cannot set conditional_access_state to 'enabled' without at least one Break-Glass account or group in excluded_users/excluded_groups."
    }
  }
}
