# ==============================================================================
# DATA SERVICES - POSTGRESQL, STORAGE, CONTAINER REGISTRY
# ==============================================================================

# ------------------------------------------------------------------------------
# POSTGRESQL FLEXIBLE SERVER
# ------------------------------------------------------------------------------

module "postgresql" {
  source = "../../modules/PostgreSQL-Flexible-Server"

  resource_group_name = module.rg_data.rg_name
  location            = var.location

  server_name = "psql-${var.project_name}-${var.environment}"

  # Admin Credentials
  administrator_login    = var.admin_username
  administrator_password = var.admin_password

  # SKU Configuration
  sku_name   = var.postgresql_sku_name
  storage_mb = var.postgresql_storage_mb

  # PostgreSQL Version
  version = "15"

  # Network Configuration
  delegated_subnet_id = azurerm_subnet.postgresql_delegated.id
  private_dns_zone_id = azurerm_private_dns_zone.postgresql.id

  # High Availability
  high_availability_enabled = var.postgresql_high_availability
  high_availability_mode    = "ZoneRedundant"
  standby_availability_zone = "2"

  # Backup Configuration
  backup_retention_days  = var.postgresql_backup_retention_days
  geo_redundant_backup_enabled = var.postgresql_geo_redundant_backup

  # CMK Encryption (optional)
  cmk_enabled                          = var.enable_cmk_encryption
  cmk_key_vault_key_id                 = var.enable_cmk_encryption ? azurerm_key_vault_key.postgresql[0].id : null
  cmk_primary_user_assigned_identity_id = var.enable_cmk_encryption ? azurerm_user_assigned_identity.postgresql_cmk.id : null

  tags = merge(var.tags, { Purpose = "ERP-Database" })

  depends_on = [
    azurerm_private_dns_zone_virtual_network_link.postgresql_spoke
  ]
}

# Delegated Subnet for PostgreSQL (required for flexible server)
resource "azurerm_subnet" "postgresql_delegated" {
  name                 = "snet-postgresql"
  resource_group_name  = module.rg_spoke_network.rg_name
  virtual_network_name = module.spoke_vnet.vnet_name
  address_prefixes     = ["10.1.6.0/24"]

  delegation {
    name = "postgresql-delegation"
    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

# ------------------------------------------------------------------------------
# STORAGE ACCOUNT
# ------------------------------------------------------------------------------

module "storage_account" {
  source = "../../modules/Storage-Accounts"

  resource_group_name = module.rg_data.rg_name
  location            = var.location

  storage_account_name = "st${var.project_name}${var.environment}${random_string.storage_suffix.result}"

  # SKU Configuration
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_replication_type
  account_kind             = "StorageV2"

  # Security Settings
  public_network_access_enabled   = false
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = true
  allow_nested_items_to_be_public = false

  # Blob Properties
  enable_versioning           = true
  change_feed_enabled         = true
  last_access_time_enabled    = true
  delete_retention_days       = 30
  container_delete_retention_days = 30

  # CMK Encryption (optional)
  cmk_enabled                   = var.enable_cmk_encryption
  cmk_key_vault_key_id          = var.enable_cmk_encryption ? azurerm_key_vault_key.storage[0].id : null
  cmk_user_assigned_identity_id = var.enable_cmk_encryption ? azurerm_user_assigned_identity.storage_cmk.id : null

  tags = merge(var.tags, { Purpose = "ERP-Data-Storage" })
}

# Random suffix for globally unique storage account name
resource "random_string" "storage_suffix" {
  length  = 6
  special = false
  upper   = false
}

# ------------------------------------------------------------------------------
# AZURE CONTAINER REGISTRY
# ------------------------------------------------------------------------------

module "container_registry" {
  source = "../../modules/Azure-Container-Registries"

  resource_group_name = module.rg_data.rg_name
  location            = var.location

  acr_name = "acr${var.project_name}${var.environment}${random_string.acr_suffix.result}"

  # SKU Configuration
  sku                       = var.acr_sku
  zone_redundancy_enabled   = var.acr_zone_redundancy_enabled

  # Network Configuration
  public_network_access_enabled = false

  # Security Features
  quarantine_policy_enabled = true
  trust_policy_enabled      = true
  retention_policy_enabled  = true
  retention_policy_days     = 30

  # Admin User (disabled for production)
  admin_enabled = false

  # CMK Encryption (optional - requires Premium SKU)
  cmk_enabled                   = var.enable_cmk_encryption && var.acr_sku == "Premium"
  cmk_key_vault_key_id          = var.enable_cmk_encryption && var.acr_sku == "Premium" ? azurerm_key_vault_key.acr[0].id : null
  cmk_user_assigned_identity_id = var.enable_cmk_encryption && var.acr_sku == "Premium" ? azurerm_user_assigned_identity.acr_cmk.id : null

  tags = merge(var.tags, { Purpose = "Container-Images" })
}

# Random suffix for globally unique ACR name
resource "random_string" "acr_suffix" {
  length  = 6
  special = false
  upper   = false
}
