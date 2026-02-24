# Additional Variables for Enhanced AKS Configuration

# Maintenance Window
variable "maintenance_window_enabled" {
  description = "Whether to enable custom maintenance window"
  type        = bool
  default     = false
}

# Node Pool Settings
variable "node_public_ip_enabled" {
  description = "Whether nodes should have public IPs"
  type        = bool
  default     = false
}

variable "only_critical_addons_enabled" {
  description = "Whether only critical system addons should run on system node pool"
  type        = bool
  default     = false
}

# Key Vault Secrets Provider
variable "key_vault_secrets_rotation_enabled" {
  description = "Whether secret rotation is enabled for Key Vault secrets provider"
  type        = bool
  default     = false
}

variable "key_vault_secrets_rotation_interval" {
  description = "The interval for secret rotation (e.g., 2m)"
  type        = string
  default     = "2m"
}

# Azure Policy
variable "azure_policy_enabled" {
  description = "Whether Azure Policy is enabled"
  type        = bool
  default     = true
}

# Disk Encryption Set (CMK Support)
variable "disk_encryption_set_id" {
  description = "The ID of the Disk Encryption Set for CMK encryption of OS and data disks"
  type        = string
  default     = null
}

# Tags
variable "tags" {
  description = "Tags to apply to all AKS resources"
  type        = map(string)
  default     = {}
}
