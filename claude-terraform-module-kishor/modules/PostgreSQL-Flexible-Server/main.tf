resource "azurerm_postgresql_flexible_server" "postgresql_flexible_server" {
  name                = var.server_name
  resource_group_name = var.resource_group_name
  location            = var.location
  version             = var.postgresql_version
  sku_name            = var.sku_name

  # Admin Credentials (optional if using Azure AD only)
  administrator_login    = var.password_auth_enabled ? var.admin_username : null
  administrator_password = var.password_auth_enabled ? var.admin_password : null

  # Network Configuration
  delegated_subnet_id       = var.delegated_subnet_id
  private_dns_zone_id       = var.private_dns_zone_id
  public_network_access_enabled = var.public_network_access_enabled

  # Storage Configuration
  storage_mb        = var.storage_mb
  storage_tier      = var.storage_tier
  auto_grow_enabled = var.auto_grow_enabled

  # Backup Configuration
  backup_retention_days        = var.backup_retention_days
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled

  # High Availability
  dynamic "high_availability" {
    for_each = var.high_availability_enabled ? [1] : []
    content {
      mode                      = var.high_availability_mode
      standby_availability_zone = var.standby_availability_zone
    }
  }

  # Availability Zone
  zone = var.zone

  # Customer Managed Key (CMK) Encryption - Optional
  dynamic "customer_managed_key" {
    for_each = var.cmk_enabled ? [1] : []
    content {
      key_vault_key_id                     = var.cmk_key_vault_key_id
      primary_user_assigned_identity_id    = var.cmk_primary_user_assigned_identity_id
      geo_backup_key_vault_key_id          = var.cmk_geo_backup_key_vault_key_id
      geo_backup_user_assigned_identity_id = var.cmk_geo_backup_user_assigned_identity_id
    }
  }

  # Identity for CMK
  dynamic "identity" {
    for_each = var.cmk_enabled ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = [var.cmk_primary_user_assigned_identity_id]
    }
  }

  # Authentication
  authentication {
    active_directory_auth_enabled = var.active_directory_auth_enabled
    password_auth_enabled         = var.password_auth_enabled
    tenant_id                     = var.active_directory_auth_enabled ? var.tenant_id : null
  }

  # Maintenance Window
  dynamic "maintenance_window" {
    for_each = var.maintenance_window_enabled ? [1] : []
    content {
      day_of_week  = var.maintenance_window_day_of_week
      start_hour   = var.maintenance_window_start_hour
      start_minute = var.maintenance_window_start_minute
    }
  }

  tags = var.tags
}

# Azure AD Administrator (optional)
resource "azurerm_postgresql_flexible_server_active_directory_administrator" "ad_admin" {
  count = var.active_directory_auth_enabled && var.ad_admin_object_id != null ? 1 : 0

  server_name         = azurerm_postgresql_flexible_server.postgresql_flexible_server.name
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id
  object_id           = var.ad_admin_object_id
  principal_name      = var.ad_admin_principal_name
  principal_type      = var.ad_admin_principal_type
}
