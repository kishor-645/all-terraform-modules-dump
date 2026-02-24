# ==============================================================================
# PRIVATE DNS ZONES AND VNET LINKS
# ==============================================================================

# ------------------------------------------------------------------------------
# PRIVATE DNS ZONE FOR POSTGRESQL
# ------------------------------------------------------------------------------

resource "azurerm_private_dns_zone" "postgresql" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = module.rg_spoke_network.rg_name
  tags                = var.tags
}

# Link PostgreSQL DNS Zone to Spoke VNet
resource "azurerm_private_dns_zone_virtual_network_link" "postgresql_spoke" {
  name                  = "pdnslink-postgresql-spoke"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.postgresql.name
  virtual_network_id    = module.spoke_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# Link PostgreSQL DNS Zone to Hub VNet
resource "azurerm_private_dns_zone_virtual_network_link" "postgresql_hub" {
  name                  = "pdnslink-postgresql-hub"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.postgresql.name
  virtual_network_id    = module.hub_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# ------------------------------------------------------------------------------
# PRIVATE DNS ZONE FOR STORAGE ACCOUNT (BLOB)
# ------------------------------------------------------------------------------

resource "azurerm_private_dns_zone" "storage_blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = module.rg_spoke_network.rg_name
  tags                = var.tags
}

# Link Storage Blob DNS Zone to Spoke VNet
resource "azurerm_private_dns_zone_virtual_network_link" "storage_blob_spoke" {
  name                  = "pdnslink-blob-spoke"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.storage_blob.name
  virtual_network_id    = module.spoke_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# Link Storage Blob DNS Zone to Hub VNet
resource "azurerm_private_dns_zone_virtual_network_link" "storage_blob_hub" {
  name                  = "pdnslink-blob-hub"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.storage_blob.name
  virtual_network_id    = module.hub_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# ------------------------------------------------------------------------------
# PRIVATE DNS ZONE FOR STORAGE ACCOUNT (FILE)
# ------------------------------------------------------------------------------

resource "azurerm_private_dns_zone" "storage_file" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = module.rg_spoke_network.rg_name
  tags                = var.tags
}

# Link Storage File DNS Zone to Spoke VNet
resource "azurerm_private_dns_zone_virtual_network_link" "storage_file_spoke" {
  name                  = "pdnslink-file-spoke"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.storage_file.name
  virtual_network_id    = module.spoke_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# Link Storage File DNS Zone to Hub VNet
resource "azurerm_private_dns_zone_virtual_network_link" "storage_file_hub" {
  name                  = "pdnslink-file-hub"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.storage_file.name
  virtual_network_id    = module.hub_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# ------------------------------------------------------------------------------
# PRIVATE DNS ZONE FOR CONTAINER REGISTRY
# ------------------------------------------------------------------------------

resource "azurerm_private_dns_zone" "acr" {
  name                = "privatelink.azurecr.io"
  resource_group_name = module.rg_spoke_network.rg_name
  tags                = var.tags
}

# Link ACR DNS Zone to Spoke VNet
resource "azurerm_private_dns_zone_virtual_network_link" "acr_spoke" {
  name                  = "pdnslink-acr-spoke"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.acr.name
  virtual_network_id    = module.spoke_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# Link ACR DNS Zone to Hub VNet
resource "azurerm_private_dns_zone_virtual_network_link" "acr_hub" {
  name                  = "pdnslink-acr-hub"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.acr.name
  virtual_network_id    = module.hub_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# ------------------------------------------------------------------------------
# PRIVATE DNS ZONE FOR KEY VAULT
# ------------------------------------------------------------------------------

resource "azurerm_private_dns_zone" "key_vault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = module.rg_spoke_network.rg_name
  tags                = var.tags
}

# Link Key Vault DNS Zone to Spoke VNet
resource "azurerm_private_dns_zone_virtual_network_link" "key_vault_spoke" {
  name                  = "pdnslink-keyvault-spoke"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.key_vault.name
  virtual_network_id    = module.spoke_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}

# Link Key Vault DNS Zone to Hub VNet
resource "azurerm_private_dns_zone_virtual_network_link" "key_vault_hub" {
  name                  = "pdnslink-keyvault-hub"
  resource_group_name   = module.rg_spoke_network.rg_name
  private_dns_zone_name = azurerm_private_dns_zone.key_vault.name
  virtual_network_id    = module.hub_vnet.vnet_id
  registration_enabled  = false
  tags                  = var.tags
}
