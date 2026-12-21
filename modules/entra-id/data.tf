data "azuread_client_config" "current" {}

data "azuread_authentication_strength_policy" "mfa" {
  display_name = "Multifactor authentication"
}
