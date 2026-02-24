# ==============================================================================
# SECURITY - KEY VAULT AND CUSTOMER MANAGED KEYS (CMK)
# ==============================================================================

# ------------------------------------------------------------------------------
# KEY VAULT FOR SECRETS AND CMK KEYS
# ------------------------------------------------------------------------------

module "key_vault" {
  source = "../../modules/Key-Vaults"

  resource_group_name = module.rg_security.rg_name
  location            = var.location
  key_vault_name      = "kv-${var.project_name}-${var.environment}-${random_string.unique_suffix.result}"

  sku_name = var.key_vault_sku

  # Modern Azure RBAC for Key Vault
  enable_rbac_authorization = true

  # Network Security
  network_acls_enabled       = true
  network_acls_default_action = "Deny"
  network_acls_bypass        = "AzureServices"
  network_acls_subnet_ids    = [
    "${module.hub_vnet.vnet_id}/subnets/snet-jumpbox",
    "${module.spoke_vnet.vnet_id}/subnets/snet-aks",
    "${module.spoke_vnet.vnet_id}/subnets/snet-agent-vm"
  ]

  # Security Features
  soft_delete_retention_days = 90
  purge_protection_enabled   = true

  tags = merge(var.tags, { Purpose = "CMK-Secrets-Management" })

  # Access policies not used when RBAC is enabled
  access_policies = []
}

# Random suffix for globally unique Key Vault name
resource "random_string" "unique_suffix" {
  length  = 6
  special = false
  upper   = false
}

# ------------------------------------------------------------------------------
# USER ASSIGNED MANAGED IDENTITIES FOR CMK
# ------------------------------------------------------------------------------

# Identity for PostgreSQL CMK
resource "azurerm_user_assigned_identity" "postgresql_cmk" {
  name                = "id-${var.project_name}-${var.environment}-postgresql-cmk"
  resource_group_name = module.rg_security.rg_name
  location            = var.location
  tags                = var.tags
}

# Identity for Storage Account CMK
resource "azurerm_user_assigned_identity" "storage_cmk" {
  name                = "id-${var.project_name}-${var.environment}-storage-cmk"
  resource_group_name = module.rg_security.rg_name
  location            = var.location
  tags                = var.tags
}

# Identity for Container Registry CMK
resource "azurerm_user_assigned_identity" "acr_cmk" {
  name                = "id-${var.project_name}-${var.environment}-acr-cmk"
  resource_group_name = module.rg_security.rg_name
  location            = var.location
  tags                = var.tags
}

# Identity for Disk Encryption Set (VMs and AKS)
resource "azurerm_user_assigned_identity" "disk_encryption" {
  name                = "id-${var.project_name}-${var.environment}-disk-encryption"
  resource_group_name = module.rg_security.rg_name
  location            = var.location
  tags                = var.tags
}

# ------------------------------------------------------------------------------
# KEY VAULT KEYS FOR CMK ENCRYPTION
# ------------------------------------------------------------------------------

# Key for PostgreSQL Encryption
resource "azurerm_key_vault_key" "postgresql" {
  count = var.enable_cmk_encryption ? 1 : 0

  name         = "key-postgresql-cmk"
  key_vault_id = module.key_vault.key_vault_id
  key_type     = "RSA"
  key_size     = 3072

  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]

  depends_on = [
    azurerm_role_assignment.kv_admin_current_user
  ]
}

# Key for Storage Account Encryption
resource "azurerm_key_vault_key" "storage" {
  count = var.enable_cmk_encryption ? 1 : 0

  name         = "key-storage-cmk"
  key_vault_id = module.key_vault.key_vault_id
  key_type     = "RSA"
  key_size     = 3072

  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]

  depends_on = [
    azurerm_role_assignment.kv_admin_current_user
  ]
}

# Key for Container Registry Encryption
resource "azurerm_key_vault_key" "acr" {
  count = var.enable_cmk_encryption ? 1 : 0

  name         = "key-acr-cmk"
  key_vault_id = module.key_vault.key_vault_id
  key_type     = "RSA"
  key_size     = 3072

  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]

  depends_on = [
    azurerm_role_assignment.kv_admin_current_user
  ]
}

# Key for Disk Encryption (VMs and AKS)
resource "azurerm_key_vault_key" "disk_encryption" {
  count = var.enable_cmk_encryption ? 1 : 0

  name         = "key-disk-encryption"
  key_vault_id = module.key_vault.key_vault_id
  key_type     = "RSA"
  key_size     = 3072

  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]

  depends_on = [
    azurerm_role_assignment.kv_admin_current_user
  ]
}

# ------------------------------------------------------------------------------
# DISK ENCRYPTION SET FOR VMs AND AKS
# ------------------------------------------------------------------------------

resource "azurerm_disk_encryption_set" "main" {
  count = var.enable_cmk_encryption ? 1 : 0

  name                = "des-${var.project_name}-${var.environment}"
  resource_group_name = module.rg_security.rg_name
  location            = var.location
  key_vault_key_id    = azurerm_key_vault_key.disk_encryption[0].id

  identity {
    type = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.disk_encryption.id]
  }

  tags = var.tags
}

# ------------------------------------------------------------------------------
# ROLE ASSIGNMENTS FOR CMK ACCESS
# ------------------------------------------------------------------------------

# Current user needs Key Vault Administrator to create keys
resource "azurerm_role_assignment" "kv_admin_current_user" {
  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}

# PostgreSQL Identity - Key Vault Crypto Service Encryption User
resource "azurerm_role_assignment" "postgresql_cmk" {
  count = var.enable_cmk_encryption ? 1 : 0

  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.postgresql_cmk.principal_id
}

# Storage Identity - Key Vault Crypto Service Encryption User
resource "azurerm_role_assignment" "storage_cmk" {
  count = var.enable_cmk_encryption ? 1 : 0

  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.storage_cmk.principal_id
}

# ACR Identity - Key Vault Crypto Service Encryption User
resource "azurerm_role_assignment" "acr_cmk" {
  count = var.enable_cmk_encryption ? 1 : 0

  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.acr_cmk.principal_id
}

# Disk Encryption Identity - Key Vault Crypto Service Encryption User
resource "azurerm_role_assignment" "disk_encryption_cmk" {
  count = var.enable_cmk_encryption ? 1 : 0

  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.disk_encryption.principal_id
}
