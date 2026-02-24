# ==============================================================================
# MONITORING - LOG ANALYTICS WORKSPACE
# ==============================================================================

# ------------------------------------------------------------------------------
# LOG ANALYTICS WORKSPACE
# ------------------------------------------------------------------------------

module "log_analytics" {
  source = "../../modules/Log-Analytics-Workspace"

  resource_group_name = module.rg_monitoring.rg_name
  location            = var.location

  log_analytics_workspace_name = "log-${var.project_name}-${var.environment}"
  sku                          = "PerGB2018"
  retention_in_days            = var.log_analytics_retention_days

  tags = merge(var.tags, { Purpose = "Centralized-Logging" })
}
