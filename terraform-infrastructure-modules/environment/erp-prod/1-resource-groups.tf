# ==============================================================================
# RESOURCE GROUPS
# ==============================================================================
# This file creates all resource groups for the ERP infrastructure

# Resource Group for Hub Network
module "rg_hub_network" {
  source = "../../modules/RG"

  resource_group_name = "rg-${var.project_name}-${var.environment}-hub"
  location            = var.location
  tags                = merge(var.tags, { Purpose = "Hub-Network" })
}

# Resource Group for Spoke Network
module "rg_spoke_network" {
  source = "../../modules/RG"

  resource_group_name = "rg-${var.project_name}-${var.environment}-spoke"
  location            = var.location
  tags                = merge(var.tags, { Purpose = "Spoke-Network" })
}

# Resource Group for AKS
module "rg_aks" {
  source = "../../modules/RG"

  resource_group_name = "rg-${var.project_name}-${var.environment}-aks"
  location            = var.location
  tags                = merge(var.tags, { Purpose = "AKS-Cluster" })
}

# Resource Group for Data Services
module "rg_data" {
  source = "../../modules/RG"

  resource_group_name = "rg-${var.project_name}-${var.environment}-data"
  location            = var.location
  tags                = merge(var.tags, { Purpose = "Data-Services" })
}

# Resource Group for Security
module "rg_security" {
  source = "../../modules/RG"

  resource_group_name = "rg-${var.project_name}-${var.environment}-security"
  location            = var.location
  tags                = merge(var.tags, { Purpose = "Security" })
}

# Resource Group for Monitoring
module "rg_monitoring" {
  source = "../../modules/RG"

  resource_group_name = "rg-${var.project_name}-${var.environment}-monitoring"
  location            = var.location
  tags                = merge(var.tags, { Purpose = "Monitoring" })
}

# Resource Group for Compute (VMs)
module "rg_compute" {
  source = "../../modules/RG"

  resource_group_name = "rg-${var.project_name}-${var.environment}-compute"
  location            = var.location
  tags                = merge(var.tags, { Purpose = "Compute-VMs" })
}
