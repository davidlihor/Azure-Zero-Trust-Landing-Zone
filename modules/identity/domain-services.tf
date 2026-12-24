resource "azuread_service_principal" "domain_services" {
  client_id    = "2565bd9d-da50-47d4-8b85-4c97f669dc36"
  use_existing = true
}

resource "azuread_group" "dc_admins" {
  display_name            = "AAD DC Administrators"
  security_enabled        = true
  mail_enabled            = false
  prevent_duplicate_names = true
}

resource "azurerm_active_directory_domain_service" "this" {
  name                      = var.entra_ds_domain_name
  location                  = var.location
  resource_group_name       = azurerm_resource_group.identity.name
  domain_name               = var.entra_ds_domain_name
  sku                       = var.entra_ds_sku
  domain_configuration_type = "FullySynced"

  initial_replica_set {
    subnet_id = module.spoke_vnet.subnets["adds"].resource_id
  }

  notifications {
    notify_dc_admins     = true
    notify_global_admins = true
  }

  security {
    sync_kerberos_passwords         = true
    sync_ntlm_passwords             = true
    sync_on_prem_passwords          = true
    ntlm_v1_enabled                 = false
    tls_v1_enabled                  = false
    kerberos_armoring_enabled       = true
    kerberos_rc4_encryption_enabled = false
  }

  lifecycle {
    prevent_destroy = true
  }

  tags       = local.common_tags
  depends_on = [azuread_service_principal.domain_services]
}
