# Basic Configuration
variable "vm_name" {
  description = "The name of the Windows Virtual Machine"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "location" {
  description = "The Azure region where the VM will be created"
  type        = string
}

variable "vm_size" {
  description = "The size of the Virtual Machine (e.g., Standard_D2s_v3)"
  type        = string
}

variable "availability_set_id" {
  description = "The ID of the Availability Set"
  type        = string
  default     = null
}

variable "zone" {
  description = "The Availability Zone for the VM (1, 2, or 3)"
  type        = string
  default     = null
}

# Network Configuration
variable "vnet_name" {
  description = "The name of the virtual network"
  type        = string
}

variable "subnet_name" {
  description = "The name of the subnet"
  type        = string
}

variable "subnet_id" {
  description = "The ID of the subnet"
  type        = string
}

variable "create_public_ip" {
  description = "Whether to create a public IP address"
  type        = bool
  default     = false
}

# Admin Credentials
variable "vm_admin_username" {
  description = "The admin username for the VM"
  type        = string
}

variable "vm_admin_password" {
  description = "The admin password for the VM"
  type        = string
  sensitive   = true
}

# VM Type
variable "vm_type" {
  description = "The type of the VM (for compatibility)"
  type        = string
  default     = "Windows"
}

# Security Settings
variable "encryption_at_host_enabled" {
  description = "Whether encryption at host is enabled (requires specific VM sizes)"
  type        = bool
  default     = true
}

variable "secure_boot_enabled" {
  description = "Whether secure boot is enabled (Gen2 VMs only)"
  type        = bool
  default     = false
}

variable "vtpm_enabled" {
  description = "Whether vTPM is enabled (Gen2 VMs only)"
  type        = bool
  default     = false
}

variable "patch_mode" {
  description = "The patch mode for the VM (AutomaticByOS, AutomaticByPlatform, Manual)"
  type        = string
  default     = "AutomaticByOS"
}

variable "hotpatching_enabled" {
  description = "Whether hotpatching is enabled (requires specific SKUs)"
  type        = bool
  default     = false
}

# License Type (Azure Hybrid Benefit)
variable "license_type" {
  description = "The license type for the VM (Windows_Server, Windows_Client, None)"
  type        = string
  default     = "None"
}

# Source Image
variable "image_publisher" {
  description = "The publisher of the image"
  type        = string
  default     = "MicrosoftWindowsServer"
}

variable "image_offer" {
  description = "The offer of the image"
  type        = string
  default     = "WindowsServer"
}

variable "image_sku" {
  description = "The SKU of the image"
  type        = string
  default     = "2022-Datacenter"
}

variable "image_version" {
  description = "The version of the image"
  type        = string
  default     = "latest"
}

# OS Disk
variable "os_disk_caching" {
  description = "The caching type for the OS disk (ReadWrite, ReadOnly, None)"
  type        = string
  default     = "ReadWrite"
}

variable "os_disk_storage_account_type" {
  description = "The storage account type for the OS disk (Standard_LRS, Premium_LRS, StandardSSD_LRS)"
  type        = string
  default     = "Standard_LRS"
}

variable "os_disk_size_gb" {
  description = "The size of the OS disk in GB"
  type        = number
  default     = null
}

# Customer Managed Key (CMK) for Disk Encryption
variable "cmk_enabled" {
  description = "Whether to enable Customer Managed Key (CMK) for disk encryption"
  type        = bool
  default     = false
}

variable "cmk_disk_encryption_set_id" {
  description = "The ID of the Disk Encryption Set to use for CMK"
  type        = string
  default     = null
}

# Identity
variable "identity_type" {
  description = "The type of Managed Identity (SystemAssigned, UserAssigned, or SystemAssigned, UserAssigned)"
  type        = string
  default     = "SystemAssigned"
}

variable "identity_ids" {
  description = "List of User Assigned Identity IDs"
  type        = list(string)
  default     = []
}

# Boot Diagnostics
variable "boot_diagnostics_enabled" {
  description = "Whether boot diagnostics is enabled"
  type        = bool
  default     = false
}

variable "boot_diagnostics_storage_account_uri" {
  description = "The storage account URI for boot diagnostics"
  type        = string
  default     = null
}

# NSG
variable "security_rules" {
  description = "List of security rules to apply to the NSG"
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}