resource "azurerm_data_protection_backup_vault" "main" {
  name                = "bv-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location

  datastore_type             = "VaultStore"
  redundancy                 = "ZoneRedundant"
  soft_delete                = "Off"
  retention_duration_in_days = 14
  immutability               = "Unlocked"

  identity {
    type = "SystemAssigned"
  }

  tags = local.common_tags
}

resource "azapi_resource" "vault_resource_guard_association" {
  count = var.resource_guard_id != null ? 1 : 0

  type      = "Microsoft.DataProtection/backupVaults/backupResourceGuardProxies@2025-09-01"
  name      = "DppResourceGuardProxy"
  parent_id = azurerm_data_protection_backup_vault.main.id

  body = {
    properties = {
      resourceGuardResourceId = var.resource_guard_id
    }
  }

  schema_validation_enabled = false
}

resource "azurerm_role_assignment" "vault_storage_contributor" {
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage Account Backup Contributor"
  principal_id         = azurerm_data_protection_backup_vault.main.identity[0].principal_id
}

resource "azurerm_data_protection_backup_policy_blob_storage" "main" {
  name     = "bpol-blob-${var.workload}-${var.environment}"
  vault_id = azurerm_data_protection_backup_vault.main.id

  operational_default_retention_duration = "P7D"
  vault_default_retention_duration       = "P14D"
  backup_repeating_time_intervals        = ["R/${formatdate("YYYY-MM-DD", timestamp())}T02:00:00+00:00/P1D"]

  lifecycle {
    ignore_changes = [backup_repeating_time_intervals]
  }
}

resource "azurerm_data_protection_backup_instance_blob_storage" "main" {
  name                            = "bi-blob-${azurerm_storage_account.this.name}"
  vault_id                        = azurerm_data_protection_backup_vault.main.id
  location                        = azurerm_resource_group.this.location
  storage_account_id              = azurerm_storage_account.this.id
  backup_policy_id                = azurerm_data_protection_backup_policy_blob_storage.main.id
  storage_account_container_names = [azapi_resource.blob_container.name]

  depends_on = [
    azurerm_role_assignment.vault_storage_contributor,
    azurerm_data_protection_backup_vault_customer_managed_key.main
  ]
}

resource "azurerm_role_assignment" "backup_vault_kv_crypto_user" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_data_protection_backup_vault.main.identity[0].principal_id
}

resource "azurerm_data_protection_backup_vault_customer_managed_key" "main" {
  data_protection_backup_vault_id = azurerm_data_protection_backup_vault.main.id
  key_vault_key_id                = azurerm_key_vault_key.rsa_key.versionless_id

  depends_on = [azurerm_role_assignment.backup_vault_kv_crypto_user]
}
