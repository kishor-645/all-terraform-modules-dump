# Basic Configuration
variable "resource_group_name" {
  description = "The resource group name where Key Vault will be created"
  type        = string
}

variable "location" {
  description = "The Azure region where the Key Vault will be created"
  type        = string
}

variable "key_vault_name" {
  description = "The name of the Key Vault (must be globally unique)"
  type        = string
}

variable "sku_name" {
  description = "The SKU name of the Key Vault (standard or premium)"
  type        = string
  default     = "standard"
}

# Security Settings
variable "public_network_access_enabled" {
  description = "Whether public network access is enabled for the Key Vault"
  type        = bool
  default     = false
}

variable "soft_delete_retention_days" {
  description = "Number of days to retain deleted Key Vault (7-90 days)"
  type        = number
  default     = 90
}

variable "purge_protection_enabled" {
  description = "Whether purge protection is enabled (prevents permanent deletion)"
  type        = bool
  default     = true
}

variable "enabled_for_disk_encryption" {
  description = "Whether Azure Disk Encryption can retrieve secrets and unwrap keys"
  type        = bool
  default     = false
}

variable "enabled_for_deployment" {
  description = "Whether Azure Virtual Machines can retrieve certificates"
  type        = bool
  default     = false
}

variable "enabled_for_template_deployment" {
  description = "Whether Azure Resource Manager can retrieve secrets"
  type        = bool
  default     = false
}

# RBAC vs Access Policy
variable "enable_rbac_authorization" {
  description = "Use Azure RBAC for authorization instead of access policies (recommended for production)"
  type        = bool
  default     = false
}

# Access Policies (used when enable_rbac_authorization = false)
variable "key_vault_dependency" {
  description = "Dependency for the Key Vault resource"
  type        = list(any)
  default     = []
}

variable "key_vault_id" {
  description = "ID of the Key Vault (used for access policies)"
  type        = string
  default     = ""
}

variable "tenant_id" {
  description = "Azure AD Tenant ID (auto-detected if not provided)"
  type        = string
  default     = ""
}

variable "access_policies" {
  description = "List of access policies (only used when enable_rbac_authorization = false)"
  type = list(object({
    object_id               = string
    key_permissions         = list(string)
    secret_permissions      = list(string)
    certificate_permissions = list(string)
  }))
  default = []
}

# Network ACLs
variable "network_acls_enabled" {
  description = "Whether to enable network ACLs for the Key Vault"
  type        = bool
  default     = false
}

variable "network_acls_bypass" {
  description = "Which traffic can bypass network ACLs (AzureServices, None)"
  type        = string
  default     = "AzureServices"
}

variable "network_acls_default_action" {
  description = "Default action when no rule matches (Allow or Deny)"
  type        = string
  default     = "Deny"
}

variable "network_acls_ip_rules" {
  description = "List of IP addresses or CIDR blocks allowed to access Key Vault"
  type        = list(string)
  default     = []
}

variable "network_acls_subnet_ids" {
  description = "List of virtual network subnet IDs allowed to access Key Vault"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to the Key Vault"
  type        = map(string)
  default     = {}
}
