# ==============================================================================
# GENERAL CONFIGURATION
# ==============================================================================

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "erp"
}

variable "environment" {
  description = "Environment name (prod, dev, staging)"
  type        = string
  default     = "prod"
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "eastus"
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Project     = "ERP"
    Environment = "Production"
    ManagedBy   = "Terraform"
    CostCenter  = "IT"
  }
}

# ==============================================================================
# NETWORK CONFIGURATION
# ==============================================================================

variable "hub_vnet_address_space" {
  description = "Address space for Hub VNet"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "spoke_vnet_address_space" {
  description = "Address space for Spoke VNet"
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "firewall_subnet_prefix" {
  description = "Address prefix for Azure Firewall subnet"
  type        = string
  default     = "10.0.1.0/26"
}

variable "bastion_subnet_prefix" {
  description = "Address prefix for Azure Bastion subnet"
  type        = string
  default     = "10.0.2.0/27"
}

variable "jumpbox_subnet_prefix" {
  description = "Address prefix for Jump Box subnet"
  type        = string
  default     = "10.0.3.0/24"
}

variable "aks_subnet_prefix" {
  description = "Address prefix for AKS subnet"
  type        = string
  default     = "10.1.0.0/22"
}

variable "agent_vm_subnet_prefix" {
  description = "Address prefix for Agent VM subnet"
  type        = string
  default     = "10.1.4.0/24"
}

variable "private_endpoint_subnet_prefix" {
  description = "Address prefix for Private Endpoints subnet"
  type        = string
  default     = "10.1.5.0/24"
}

# ==============================================================================
# AKS CONFIGURATION
# ==============================================================================

variable "aks_kubernetes_version" {
  description = "Kubernetes version for AKS"
  type        = string
  default     = "1.28.3"
}

variable "aks_system_node_count" {
  description = "Number of system nodes in AKS"
  type        = number
  default     = 3
}

variable "aks_system_node_vm_size" {
  description = "VM size for AKS system nodes"
  type        = string
  default     = "Standard_D4s_v3"
}

variable "aks_enable_auto_scaling" {
  description = "Enable autoscaling for AKS nodes"
  type        = bool
  default     = true
}

variable "aks_min_count" {
  description = "Minimum number of nodes for autoscaling"
  type        = number
  default     = 3
}

variable "aks_max_count" {
  description = "Maximum number of nodes for autoscaling"
  type        = number
  default     = 10
}

# ==============================================================================
# DATABASE CONFIGURATION
# ==============================================================================

variable "postgresql_sku_name" {
  description = "PostgreSQL SKU name"
  type        = string
  default     = "GP_Standard_D4s_v3"
}

variable "postgresql_storage_mb" {
  description = "PostgreSQL storage in MB"
  type        = number
  default     = 131072 # 128 GB
}

variable "postgresql_backup_retention_days" {
  description = "PostgreSQL backup retention in days"
  type        = number
  default     = 30
}

variable "postgresql_geo_redundant_backup" {
  description = "Enable geo-redundant backups for PostgreSQL"
  type        = bool
  default     = true
}

variable "postgresql_high_availability" {
  description = "Enable high availability for PostgreSQL"
  type        = bool
  default     = true
}

# ==============================================================================
# STORAGE CONFIGURATION
# ==============================================================================

variable "storage_account_tier" {
  description = "Storage account tier"
  type        = string
  default     = "Standard"
}

variable "storage_replication_type" {
  description = "Storage account replication type"
  type        = string
  default     = "GRS"
}

# ==============================================================================
# CONTAINER REGISTRY CONFIGURATION
# ==============================================================================

variable "acr_sku" {
  description = "Container Registry SKU"
  type        = string
  default     = "Premium"
}

variable "acr_zone_redundancy_enabled" {
  description = "Enable zone redundancy for ACR"
  type        = bool
  default     = true
}

# ==============================================================================
# VIRTUAL MACHINE CONFIGURATION
# ==============================================================================

variable "jumpbox_vm_size" {
  description = "VM size for Jump Box"
  type        = string
  default     = "Standard_B2ms"
}

variable "agent_vm_size" {
  description = "VM size for Agent VM"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Admin password for VMs (use from Key Vault in production)"
  type        = string
  sensitive   = true
}

# ==============================================================================
# FIREWALL CONFIGURATION
# ==============================================================================

variable "firewall_sku_tier" {
  description = "Azure Firewall SKU tier"
  type        = string
  default     = "Standard"
}

variable "firewall_threat_intel_mode" {
  description = "Firewall threat intelligence mode"
  type        = string
  default     = "Alert"
}

# ==============================================================================
# MONITORING CONFIGURATION
# ==============================================================================

variable "log_analytics_retention_days" {
  description = "Log Analytics retention in days"
  type        = number
  default     = 90
}

# ==============================================================================
# SECURITY CONFIGURATION
# ==============================================================================

variable "enable_cmk_encryption" {
  description = "Enable Customer-Managed Key encryption"
  type        = bool
  default     = true
}

variable "key_vault_sku" {
  description = "Key Vault SKU (standard or premium)"
  type        = string
  default     = "premium"
}
