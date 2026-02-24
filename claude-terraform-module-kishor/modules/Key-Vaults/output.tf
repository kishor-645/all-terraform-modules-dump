output "kv_id" {
  description = "The ID of the Key Vault"
  value       = azurerm_key_vault.kv.id
}

output "kv_name" {
  description = "The name of the Key Vault"
  value       = azurerm_key_vault.kv.name
}

output "kv_uri" {
  description = "The URI of the Key Vault"
  value       = azurerm_key_vault.kv.vault_uri
}

output "kv_tenant_id" {
  description = "The Tenant ID of the Key Vault"
  value       = data.azurerm_client_config.current.tenant_id
}

output "kv_resource_group_name" {
  description = "The resource group name of the Key Vault"
  value       = azurerm_key_vault.kv.resource_group_name
}