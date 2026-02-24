# Basic Configuration
variable "server_name" {
  description = "The name of the PostgreSQL Flexible Server"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the server will be created"
  type        = string
}

variable "location" {
  description = "The Azure region where the server will be created"
  type        = string
}

variable "postgresql_version" {
  description = "The version of PostgreSQL to use (11, 12, 13, 14, 15, 16)"
  type        = string
  default     = "16"
}

variable "sku_name" {
  description = "The SKU for the PostgreSQL server (e.g., B_Standard_B1ms, GP_Standard_D2s_v3, MO_Standard_E4s_v3)"
  type        = string
}

# Admin Credentials
variable "admin_username" {
  description = "The admin username for the PostgreSQL server (required if password_auth_enabled = true)"
  type        = string
  default     = null
}

variable "admin_password" {
  description = "The admin password for the PostgreSQL server (required if password_auth_enabled = true)"
  type        = string
  sensitive   = true
  default     = null
}

# Network Configuration
variable "delegated_subnet_id" {
  description = "The ID of the delegated subnet for private endpoint (required for private access)"
  type        = string
  default     = null
}

variable "private_dns_zone_id" {
  description = "The ID of the private DNS zone (required for private access)"
  type        = string
  default     = null
}

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled"
  type        = bool
  default     = false
}

variable "zone" {
  description = "The availability zone for the PostgreSQL server (1, 2, or 3)"
  type        = string
  default     = null
}

# Storage Configuration
variable "storage_mb" {
  description = "The storage size for the PostgreSQL server in MB (32768 to 33554432)"
  type        = number
  default     = 32768
}

variable "storage_tier" {
  description = "The storage tier (P4, P6, P10, P15, P20, P30, P40, P50, P60, P70, P80)"
  type        = string
  default     = "P30"
}

variable "auto_grow_enabled" {
  description = "Whether storage auto-grow is enabled"
  type        = bool
  default     = true
}

# Backup Configuration
variable "backup_retention_days" {
  description = "The number of days to retain backups (7 to 35 days)"
  type        = number
  default     = 7
}

variable "geo_redundant_backup_enabled" {
  description = "Whether geo-redundant backups are enabled"
  type        = bool
  default     = false
}

# High Availability
variable "high_availability_enabled" {
  description = "Whether high availability is enabled"
  type        = bool
  default     = false
}

variable "high_availability_mode" {
  description = "The high availability mode (ZoneRedundant or SameZone)"
  type        = string
  default     = "ZoneRedundant"
}

variable "standby_availability_zone" {
  description = "The availability zone for the standby server (required for ZoneRedundant HA)"
  type        = string
  default     = null
}

# Customer Managed Key (CMK) Encryption - Optional
variable "cmk_enabled" {
  description = "Whether to enable Customer Managed Key (CMK) encryption"
  type        = bool
  default     = false
}

variable "cmk_key_vault_key_id" {
  description = "The ID of the Key Vault Key to use for CMK encryption"
  type        = string
  default     = null
}

variable "cmk_primary_user_assigned_identity_id" {
  description = "The ID of the User Assigned Identity for primary region CMK encryption"
  type        = string
  default     = null
}

variable "cmk_geo_backup_key_vault_key_id" {
  description = "The ID of the Key Vault Key for geo backup encryption"
  type        = string
  default     = null
}

variable "cmk_geo_backup_user_assigned_identity_id" {
  description = "The ID of the User Assigned Identity for geo backup CMK encryption"
  type        = string
  default     = null
}

# Authentication
variable "active_directory_auth_enabled" {
  description = "Whether Azure Active Directory authentication is enabled"
  type        = bool
  default     = true
}

variable "password_auth_enabled" {
  description = "Whether password authentication is enabled"
  type        = bool
  default     = false
}

variable "tenant_id" {
  description = "The Azure AD Tenant ID (auto-detected if not provided)"
  type        = string
  default     = null
}

# Azure AD Administrator
variable "ad_admin_object_id" {
  description = "The object ID of the Azure AD administrator"
  type        = string
  default     = null
}

variable "ad_admin_principal_name" {
  description = "The principal name of the Azure AD administrator"
  type        = string
  default     = null
}

variable "ad_admin_principal_type" {
  description = "The principal type of the Azure AD administrator (User, Group, ServicePrincipal)"
  type        = string
  default     = "Group"
}

# Maintenance Window
variable "maintenance_window_enabled" {
  description = "Whether to configure a custom maintenance window"
  type        = bool
  default     = false
}

variable "maintenance_window_day_of_week" {
  description = "The day of the week for maintenance (0 = Sunday, 6 = Saturday)"
  type        = number
  default     = 0
}

variable "maintenance_window_start_hour" {
  description = "The start hour for the maintenance window (0-23)"
  type        = number
  default     = 0
}

variable "maintenance_window_start_minute" {
  description = "The start minute for the maintenance window (0 or 30)"
  type        = number
  default     = 0
}

variable "tags" {
  description = "Tags to apply to the PostgreSQL Flexible Server"
  type        = map(string)
  default     = {}
}
