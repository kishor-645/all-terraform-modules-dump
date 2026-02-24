# ==============================================================================
# PRIVATE ENDPOINTS FOR DATA SERVICES
# ==============================================================================

# ------------------------------------------------------------------------------
# PRIVATE ENDPOINT FOR STORAGE ACCOUNT (BLOB)
# ------------------------------------------------------------------------------

module "pe_storage_blob" {
  source = "../../modules/Azure-Private-Endpoints"

  resource_group_name = module.rg_spoke_network.rg_name
  location            = var.location

  private_endpoint_name = "pe-${var.project_name}-${var.environment}-storage-blob"
  subnet_id             = "${module.spoke_vnet.vnet_id}/subnets/snet-private-endpoints"

  # Private Service Connection
  private_connection_resource_id = module.storage_account.storage_account_id
  subresource_names              = ["blob"]
  is_manual_connection           = false

  # Private DNS Zone Integration
  private_dns_zone_group_name = "blob-dns-zone-group"
  private_dns_zone_ids        = [azurerm_private_dns_zone.storage_blob.id]

  tags = merge(var.tags, { Service = "Storage-Blob" })
}

# ------------------------------------------------------------------------------
# PRIVATE ENDPOINT FOR STORAGE ACCOUNT (FILE)
# ------------------------------------------------------------------------------

module "pe_storage_file" {
  source = "../../modules/Azure-Private-Endpoints"

  resource_group_name = module.rg_spoke_network.rg_name
  location            = var.location

  private_endpoint_name = "pe-${var.project_name}-${var.environment}-storage-file"
  subnet_id             = "${module.spoke_vnet.vnet_id}/subnets/snet-private-endpoints"

  # Private Service Connection
  private_connection_resource_id = module.storage_account.storage_account_id
  subresource_names              = ["file"]
  is_manual_connection           = false

  # Private DNS Zone Integration
  private_dns_zone_group_name = "file-dns-zone-group"
  private_dns_zone_ids        = [azurerm_private_dns_zone.storage_file.id]

  tags = merge(var.tags, { Service = "Storage-File" })
}

# ------------------------------------------------------------------------------
# PRIVATE ENDPOINT FOR CONTAINER REGISTRY
# ------------------------------------------------------------------------------

module "pe_acr" {
  source = "../../modules/Azure-Private-Endpoints"

  resource_group_name = module.rg_spoke_network.rg_name
  location            = var.location

  private_endpoint_name = "pe-${var.project_name}-${var.environment}-acr"
  subnet_id             = "${module.spoke_vnet.vnet_id}/subnets/snet-private-endpoints"

  # Private Service Connection
  private_connection_resource_id = module.container_registry.acr_id
  subresource_names              = ["registry"]
  is_manual_connection           = false

  # Private DNS Zone Integration
  private_dns_zone_group_name = "acr-dns-zone-group"
  private_dns_zone_ids        = [azurerm_private_dns_zone.acr.id]

  tags = merge(var.tags, { Service = "Container-Registry" })
}

# ------------------------------------------------------------------------------
# PRIVATE ENDPOINT FOR KEY VAULT
# ------------------------------------------------------------------------------

module "pe_key_vault" {
  source = "../../modules/Azure-Private-Endpoints"

  resource_group_name = module.rg_spoke_network.rg_name
  location            = var.location

  private_endpoint_name = "pe-${var.project_name}-${var.environment}-keyvault"
  subnet_id             = "${module.spoke_vnet.vnet_id}/subnets/snet-private-endpoints"

  # Private Service Connection
  private_connection_resource_id = module.key_vault.key_vault_id
  subresource_names              = ["vault"]
  is_manual_connection           = false

  # Private DNS Zone Integration
  private_dns_zone_group_name = "keyvault-dns-zone-group"
  private_dns_zone_ids        = [azurerm_private_dns_zone.key_vault.id]

  tags = merge(var.tags, { Service = "Key-Vault" })
}
