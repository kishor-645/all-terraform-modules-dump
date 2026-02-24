# ==============================================================================
# OUTPUTS
# ==============================================================================

# ------------------------------------------------------------------------------
# RESOURCE GROUP OUTPUTS
# ------------------------------------------------------------------------------

output "resource_group_names" {
  description = "Names of all resource groups"
  value = {
    hub_network = module.rg_hub_network.rg_name
    spoke_network = module.rg_spoke_network.rg_name
    aks = module.rg_aks.rg_name
    data = module.rg_data.rg_name
    security = module.rg_security.rg_name
    monitoring = module.rg_monitoring.rg_name
    compute = module.rg_compute.rg_name
  }
}

# ------------------------------------------------------------------------------
# NETWORK OUTPUTS
# ------------------------------------------------------------------------------

output "hub_vnet_id" {
  description = "Hub VNet ID"
  value       = module.hub_vnet.vnet_id
}

output "spoke_vnet_id" {
  description = "Spoke VNet ID"
  value       = module.spoke_vnet.vnet_id
}

output "firewall_private_ip" {
  description = "Azure Firewall private IP address"
  value       = module.azure_firewall.firewall_private_ip
}

output "firewall_public_ip" {
  description = "Azure Firewall public IP address"
  value       = azurerm_public_ip.firewall.ip_address
}

# ------------------------------------------------------------------------------
# SECURITY OUTPUTS
# ------------------------------------------------------------------------------

output "key_vault_id" {
  description = "Key Vault ID"
  value       = module.key_vault.key_vault_id
}

output "key_vault_uri" {
  description = "Key Vault URI"
  value       = module.key_vault.key_vault_uri
}

output "disk_encryption_set_id" {
  description = "Disk Encryption Set ID (if CMK enabled)"
  value       = var.enable_cmk_encryption ? azurerm_disk_encryption_set.main[0].id : null
}

# ------------------------------------------------------------------------------
# AKS OUTPUTS
# ------------------------------------------------------------------------------

output "aks_cluster_name" {
  description = "AKS cluster name"
  value       = module.aks_cluster.aks_cluster_name
}

output "aks_cluster_id" {
  description = "AKS cluster ID"
  value       = module.aks_cluster.aks_cluster_id
}

output "aks_fqdn" {
  description = "AKS cluster FQDN"
  value       = module.aks_cluster.aks_fqdn
}

output "aks_node_resource_group" {
  description = "AKS node resource group"
  value       = module.aks_cluster.aks_node_resource_group
}

output "aks_identity_principal_id" {
  description = "AKS managed identity principal ID"
  value       = module.aks_cluster.aks_identity_principal_id
}

# ------------------------------------------------------------------------------
# DATABASE OUTPUTS
# ------------------------------------------------------------------------------

output "postgresql_server_name" {
  description = "PostgreSQL server name"
  value       = module.postgresql.postgresql_server_name
}

output "postgresql_fqdn" {
  description = "PostgreSQL server FQDN"
  value       = module.postgresql.postgresql_server_fqdn
}

output "postgresql_connection_string" {
  description = "PostgreSQL connection string (without password)"
  value       = "postgresql://${var.admin_username}@${module.postgresql.postgresql_server_name}:PASSWORD@${module.postgresql.postgresql_server_name}.postgres.database.azure.com/postgres?sslmode=require"
  sensitive   = true
}

# ------------------------------------------------------------------------------
# STORAGE OUTPUTS
# ------------------------------------------------------------------------------

output "storage_account_name" {
  description = "Storage account name"
  value       = module.storage_account.storage_account_name
}

output "storage_account_id" {
  description = "Storage account ID"
  value       = module.storage_account.storage_account_id
}

output "storage_primary_blob_endpoint" {
  description = "Storage primary blob endpoint"
  value       = module.storage_account.primary_blob_endpoint
}

# ------------------------------------------------------------------------------
# CONTAINER REGISTRY OUTPUTS
# ------------------------------------------------------------------------------

output "acr_name" {
  description = "Container Registry name"
  value       = module.container_registry.acr_name
}

output "acr_id" {
  description = "Container Registry ID"
  value       = module.container_registry.acr_id
}

output "acr_login_server" {
  description = "Container Registry login server"
  value       = module.container_registry.acr_login_server
}

# ------------------------------------------------------------------------------
# MONITORING OUTPUTS
# ------------------------------------------------------------------------------

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  value       = module.log_analytics.log_analytics_workspace_id
}

output "log_analytics_workspace_name" {
  description = "Log Analytics workspace name"
  value       = module.log_analytics.log_analytics_workspace_name
}

# ------------------------------------------------------------------------------
# VM OUTPUTS
# ------------------------------------------------------------------------------

output "jumpbox_vm_name" {
  description = "Jump box VM name"
  value       = module.jumpbox_vm.vm_name
}

output "jumpbox_private_ip" {
  description = "Jump box private IP address"
  value       = module.jumpbox_vm.private_ip_address
}

output "agent_vm_name" {
  description = "Agent VM name"
  value       = module.agent_vm.vm_name
}

output "agent_vm_private_ip" {
  description = "Agent VM private IP address"
  value       = module.agent_vm.private_ip_address
}

# ------------------------------------------------------------------------------
# BASTION OUTPUTS
# ------------------------------------------------------------------------------

output "bastion_host_name" {
  description = "Bastion host name"
  value       = azurerm_bastion_host.main.name
}

output "bastion_dns_name" {
  description = "Bastion DNS name"
  value       = azurerm_bastion_host.main.dns_name
}

# ------------------------------------------------------------------------------
# CONNECTION INFO
# ------------------------------------------------------------------------------

output "connection_info" {
  description = "Connection information for accessing resources"
  value = {
    bastion_url = "https://portal.azure.com/#@/resource${azurerm_bastion_host.main.id}/connect"
    aks_get_credentials = "az aks get-credentials --resource-group ${module.rg_aks.rg_name} --name ${module.aks_cluster.aks_cluster_name} --admin"
    acr_login = "az acr login --name ${module.container_registry.acr_name}"
  }
}
