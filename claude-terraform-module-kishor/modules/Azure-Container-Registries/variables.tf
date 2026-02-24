# Basic Configuration
variable "resource_group_name" {
  description = "The name of the resource group where ACR will be created"
  type        = string
}

variable "location" {
  description = "The Azure region where the ACR will be created"
  type        = string
}

variable "acr_name" {
  description = "The name of the Azure Container Registry (alphanumeric only)"
  type        = string
}

variable "sku" {
  description = "The SKU tier of the ACR (Basic, Standard, Premium)"
  type        = string
  default     = "Standard"
}

# Security Settings
variable "admin_enabled" {
  description = "Whether admin user is enabled (not recommended for production)"
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled for the ACR"
  type        = bool
  default     = false
}

variable "network_rule_bypass_option" {
  description = "Whether to allow trusted Azure services to access (AzureServices or None)"
  type        = string
  default     = "AzureServices"
}

variable "zone_redundancy_enabled" {
  description = "Whether zone redundancy is enabled (Premium SKU only)"
  type        = bool
  default     = false
}

variable "export_policy_enabled" {
  description = "Whether export policy is enabled"
  type        = bool
  default     = true
}

variable "quarantine_policy_enabled" {
  description = "Whether quarantine policy is enabled (Premium SKU only)"
  type        = bool
  default     = false
}

variable "data_endpoint_enabled" {
  description = "Whether dedicated data endpoints are enabled (Premium SKU only)"
  type        = bool
  default     = false
}

# Network Rules (Premium SKU only)
variable "network_rules_enabled" {
  description = "Whether to enable network rules (requires Premium SKU)"
  type        = bool
  default     = false
}

variable "network_rules_default_action" {
  description = "Default action for network rules (Allow or Deny)"
  type        = string
  default     = "Deny"
}

variable "network_rules_ip_rules" {
  description = "List of IP addresses or CIDR blocks allowed to access ACR"
  type        = list(string)
  default     = []
}

variable "network_rules_subnet_ids" {
  description = "List of virtual network subnet IDs allowed to access ACR"
  type        = list(string)
  default     = []
}

# Retention Policy (Premium SKU only)
variable "retention_policy_enabled" {
  description = "Whether to enable retention policy for untagged manifests (Premium SKU only)"
  type        = bool
  default     = false
}

variable "retention_policy_days" {
  description = "Number of days to retain untagged manifests"
  type        = number
  default     = 7
}

# Trust Policy (Premium SKU only)
variable "trust_policy_enabled" {
  description = "Whether to enable content trust (image signing) policy (Premium SKU only)"
  type        = bool
  default     = false
}

# Customer Managed Key (CMK) Encryption - Optional
variable "cmk_enabled" {
  description = "Whether to enable Customer Managed Key (CMK) encryption (Premium SKU only)"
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

variable "cmk_identity_client_id" {
  description = "The Client ID of the User Assigned Identity"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to the ACR resource"
  type        = map(string)
  default     = {}
}
