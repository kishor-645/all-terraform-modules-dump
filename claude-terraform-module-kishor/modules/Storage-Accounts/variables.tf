variable "storage_account_name" {
  description = "The name of the storage account"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "location" {
  description = "The location/region where the storage account is created"
  type        = string
}

variable "account_tier" {
  description = "The performance tier of the storage account (Standard or Premium)"
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "The replication type for the storage account (LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS)"
  type        = string
  default     = "LRS"
}

variable "account_kind" {
  description = "The kind of storage account (BlobStorage, BlockBlobStorage, FileStorage, Storage, StorageV2)"
  type        = string
  default     = "StorageV2"
}

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled for the storage account"
  type        = bool
  default     = false
}

variable "infrastructure_encryption_enabled" {
  description = "Whether infrastructure encryption is enabled (double encryption)"
  type        = bool
  default     = false
}

variable "allow_nested_items_to_be_public" {
  description = "Whether to allow public access to blob containers and blobs"
  type        = bool
  default     = false
}

variable "shared_access_key_enabled" {
  description = "Whether the storage account permits requests to be authorized with the account access key"
  type        = bool
  default     = true
}

variable "https_traffic_only_enabled" {
  description = "Whether to force HTTPS traffic only"
  type        = bool
  default     = true
}

variable "min_tls_version" {
  description = "The minimum supported TLS version for the storage account"
  type        = string
  default     = "TLS1_2"
}

# Customer Managed Key (CMK) Variables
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

variable "cmk_user_assigned_identity_id" {
  description = "The ID of the User Assigned Identity to use for CMK encryption"
  type        = string
  default     = null
}

variable "cmk_key_version" {
  description = "The version of the Key Vault Key (optional, uses latest if not specified)"
  type        = string
  default     = null
}

# Blob Properties Variables
variable "blob_delete_retention_days" {
  description = "Number of days to retain deleted blobs"
  type        = number
  default     = 7
}

variable "container_delete_retention_days" {
  description = "Number of days to retain deleted containers"
  type        = number
  default     = 7
}

variable "blob_versioning_enabled" {
  description = "Whether to enable blob versioning"
  type        = bool
  default     = false
}

variable "blob_change_feed_enabled" {
  description = "Whether to enable blob change feed"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to the storage account"
  type        = map(string)
  default     = {}
}
