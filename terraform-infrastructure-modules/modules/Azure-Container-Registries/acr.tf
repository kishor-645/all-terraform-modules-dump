resource "azurerm_container_registry" "acr" {
  name                     = var.acr_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  sku                      = var.sku
  admin_enabled            = var.admin_enabled
  zone_redundancy_enabled  = var.zone_redundancy_enabled
  export_policy_enabled    = var.export_policy_enabled
  quarantine_policy_enabled = var.quarantine_policy_enabled
  data_endpoint_enabled    = var.data_endpoint_enabled

  # Security Settings
  public_network_access_enabled = var.public_network_access_enabled
  network_rule_bypass_option    = var.network_rule_bypass_option

  # Network Rules (for Premium SKU)
  dynamic "network_rule_set" {
    for_each = var.network_rules_enabled && var.sku == "Premium" ? [1] : []
    content {
      default_action = var.network_rules_default_action

      dynamic "ip_rule" {
        for_each = var.network_rules_ip_rules
        content {
          action   = "Allow"
          ip_range = ip_rule.value
        }
      }

      dynamic "virtual_network" {
        for_each = var.network_rules_subnet_ids
        content {
          action    = "Allow"
          subnet_id = virtual_network.value
        }
      }
    }
  }

  # Retention Policy (for Premium SKU)
  dynamic "retention_policy_in_days" {
    for_each = var.retention_policy_enabled && var.sku == "Premium" ? [1] : []
    content {
      days    = var.retention_policy_days
      enabled = true
    }
  }

  # Trust Policy (for Premium SKU)
  dynamic "trust_policy_enabled" {
    for_each = var.trust_policy_enabled && var.sku == "Premium" ? [1] : []
    content {
      enabled = true
    }
  }

  # Customer Managed Key (CMK) Encryption - Optional
  dynamic "encryption" {
    for_each = var.cmk_enabled ? [1] : []
    content {
      key_vault_key_id   = var.cmk_key_vault_key_id
      identity_client_id = var.cmk_identity_client_id
    }
  }

  # Identity for CMK encryption
  dynamic "identity" {
    for_each = var.cmk_enabled ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = [var.cmk_user_assigned_identity_id]
    }
  }

  tags = var.tags
}