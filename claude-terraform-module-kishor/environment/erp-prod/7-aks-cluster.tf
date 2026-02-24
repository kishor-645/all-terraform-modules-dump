# ==============================================================================
# AKS CLUSTER - PRIVATE CLUSTER FOR ODOO WORKLOAD
# ==============================================================================

# ------------------------------------------------------------------------------
# PRIVATE AKS CLUSTER
# ------------------------------------------------------------------------------

module "aks_cluster" {
  source = "../../modules/AKS-Private-Cluster"

  resource_group_name = module.rg_aks.rg_name
  location            = var.location

  # Cluster Configuration
  aks_cluster_name   = "aks-${var.project_name}-${var.environment}"
  dns_prefix         = "${var.project_name}-${var.environment}"
  kubernetes_version = var.aks_kubernetes_version

  # Private Cluster
  private_cluster_enabled = true

  # Identity
  identity_type = "SystemAssigned"

  # SKU Tier
  sku_tier = "Standard"

  # Default Node Pool Configuration
  default_node_pool_name         = "system"
  node_count                     = var.aks_system_node_count
  vm_size                        = var.aks_system_node_vm_size
  aks_vnet_subnet_id             = "${module.spoke_vnet.vnet_id}/subnets/snet-aks"
  default_node_pool_auto_scaling = var.aks_enable_auto_scaling
  default_node_pool_min_count    = var.aks_min_count
  default_node_pool_max_count    = var.aks_max_count
  default_node_pool_zones        = ["1", "2", "3"]

  # Network Configuration
  network_plugin   = "azure"
  network_policy   = "calico"
  load_balancer_sku = "standard"
  outbound_type    = "loadBalancer"
  dns_service_ip   = "10.2.0.10"
  service_cidr     = "10.2.0.0/16"

  # RBAC
  role_based_access_control_enabled = true

  # Network Integration
  spoke_vnet_id   = module.spoke_vnet.vnet_id
  spoke_subnet_id = "${module.spoke_vnet.vnet_id}/subnets/snet-aks"

  # Integration with ACR and Key Vault
  acr_id = module.container_registry.acr_id
  kv_id  = module.key_vault.key_vault_id

  # Maintenance Window
  day_of_month = 1
  day_of_week  = "Sunday"
  duration     = 4
  frequency    = "Weekly"
  interval     = 1
  start_date   = "2025-01-01"
  start_time   = "02:00"
  utc_offset   = "-05:00"

  # CMK Disk Encryption (optional)
  disk_encryption_set_id = var.enable_cmk_encryption ? azurerm_disk_encryption_set.main[0].id : null

  depends_on = [
    module.azure_firewall
  ]
}

# ------------------------------------------------------------------------------
# AGENT VM FOR AKS MANAGEMENT
# ------------------------------------------------------------------------------

module "agent_vm" {
  source = "../../modules/Linux-Virtual-Machines"

  resource_group_name = module.rg_compute.rg_name
  location            = var.location

  vm_name           = "vm-${var.project_name}-${var.environment}-agent"
  vm_size           = var.agent_vm_size
  admin_username    = var.admin_username
  admin_password    = var.admin_password
  disable_password_authentication = false

  # OS Disk Configuration
  os_disk_caching           = "ReadWrite"
  os_disk_storage_account_type = "Premium_LRS"
  os_disk_size_gb           = 128

  # Source Image
  source_image_publisher = "Canonical"
  source_image_offer     = "0001-com-ubuntu-server-jammy"
  source_image_sku       = "22_04-lts-gen2"
  source_image_version   = "latest"

  # Network Configuration
  subnet_id              = "${module.spoke_vnet.vnet_id}/subnets/snet-agent-vm"
  private_ip_allocation  = "Dynamic"

  # No public IP - access via Jump Box
  create_public_ip       = false

  # Security Features
  enable_secure_boot     = true
  enable_vtpm            = true

  # CMK Encryption (optional)
  cmk_enabled                = var.enable_cmk_encryption
  cmk_disk_encryption_set_id = var.enable_cmk_encryption ? azurerm_disk_encryption_set.main[0].id : null

  tags = merge(var.tags, { Purpose = "AKS-Agent" })
}
