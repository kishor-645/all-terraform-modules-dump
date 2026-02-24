# Azure Key Vault Module Guide

## Overview

This module creates and manages Azure Key Vault with modern security features including Azure RBAC authorization, network ACLs, and comprehensive access control options.

## Features

✅ **Azure RBAC Authorization** - Modern authorization method (recommended)
✅ **Access Policies** - Traditional access policy support
✅ **Network ACLs** - IP and subnet-based access control
✅ **Soft Delete & Purge Protection** - Data protection and recovery
✅ **Deployment Integration** - VM, disk encryption, template deployment support
✅ **Security by Default** - 90-day soft delete, purge protection, private access

## Module Files

```
modules/Key-Vaults/
├── key_vault.tf        # Main Key Vault resource
├── access_policy.tf    # Access policies (when not using RBAC)
├── variables.tf        # Input variables
└── output.tf          # Output values
```

## Usage Examples

### Example 1: Basic Key Vault with RBAC (Recommended)

```hcl
module "keyvault_rbac" {
  source = "./modules/Key-Vaults"

  key_vault_name      = "kv-prod-app-eus-001"
  resource_group_name = "rg-security-prod"
  location            = "eastus"
  sku_name            = "standard"

  # Use Azure RBAC (modern approach)
  enable_rbac_authorization = true

  # Security settings
  public_network_access_enabled = false
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Grant access using Azure RBAC
resource "azurerm_role_assignment" "app_secrets" {
  scope                = module.keyvault_rbac.kv_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

resource "azurerm_role_assignment" "admin_all" {
  scope                = module.keyvault_rbac.kv_id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}
```

### Example 2: Key Vault with Access Policies

```hcl
data "azurerm_client_config" "current" {}

module "keyvault_policy" {
  source = "./modules/Key-Vaults"

  key_vault_name      = "kv-prod-legacy-001"
  resource_group_name = "rg-security-prod"
  location            = "eastus"
  sku_name            = "standard"

  # Use Access Policies (traditional approach)
  enable_rbac_authorization = false

  # Access policies for different users/apps
  access_policies = [
    {
      object_id = data.azurerm_client_config.current.object_id
      key_permissions = [
        "Get", "List", "Create", "Delete", "Update",
        "Recover", "Purge", "Backup", "Restore"
      ]
      secret_permissions = [
        "Get", "List", "Set", "Delete",
        "Recover", "Purge", "Backup", "Restore"
      ]
      certificate_permissions = [
        "Get", "List", "Create", "Delete", "Update",
        "ManageContacts", "GetIssuers", "ListIssuers"
      ]
    },
    {
      object_id = azurerm_user_assigned_identity.app.principal_id
      key_permissions    = ["Get", "List"]
      secret_permissions = ["Get", "List"]
      certificate_permissions = ["Get", "List"]
    }
  ]

  tags = {
    Environment = "Production"
  }
}
```

### Example 3: Key Vault with Network ACLs

```hcl
module "keyvault_network" {
  source = "./modules/Key-Vaults"

  key_vault_name      = "kv-prod-secure-001"
  resource_group_name = "rg-security-prod"
  location            = "eastus"
  sku_name            = "premium"

  # RBAC authorization
  enable_rbac_authorization = true

  # Network restrictions
  public_network_access_enabled = false

  network_acls_enabled       = true
  network_acls_default_action = "Deny"
  network_acls_bypass        = "AzureServices"

  # Allow specific IPs and subnets
  network_acls_ip_rules = [
    "203.0.113.0/24",  # Office network
    "198.51.100.10"    # Admin workstation
  ]

  network_acls_subnet_ids = [
    azurerm_subnet.app.id,
    azurerm_subnet.aks.id
  ]

  tags = {
    Environment = "Production"
    Security    = "NetworkRestricted"
  }
}
```

### Example 4: Key Vault for Disk Encryption

```hcl
module "keyvault_disk_encryption" {
  source = "./modules/Key-Vaults"

  key_vault_name      = "kv-prod-diskenc-001"
  resource_group_name = "rg-security-prod"
  location            = "eastus"
  sku_name            = "premium"  # Premium for HSM-backed keys

  # RBAC authorization
  enable_rbac_authorization = true

  # Enable for disk encryption
  enabled_for_disk_encryption = true
  enabled_for_deployment      = true

  # Security
  public_network_access_enabled = false
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true

  tags = {
    Environment = "Production"
    Purpose     = "DiskEncryption"
  }
}

# Create encryption key
resource "azurerm_key_vault_key" "disk" {
  name         = "disk-encryption-key"
  key_vault_id = module.keyvault_disk_encryption.kv_id
  key_type     = "RSA"
  key_size     = 2048

  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]
}

# Create Disk Encryption Set
resource "azurerm_disk_encryption_set" "main" {
  name                = "des-prod-001"
  resource_group_name = "rg-security-prod"
  location            = "eastus"
  key_vault_key_id    = azurerm_key_vault_key.disk.id

  identity {
    type = "SystemAssigned"
  }
}

# Grant DES access to Key Vault
resource "azurerm_role_assignment" "des_kv" {
  scope                = module.keyvault_disk_encryption.kv_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_disk_encryption_set.main.identity[0].principal_id
}
```

### Example 5: Key Vault for Application Secrets

```hcl
module "keyvault_app" {
  source = "./modules/Key-Vaults"

  key_vault_name      = "kv-prod-myapp-001"
  resource_group_name = "rg-app-prod"
  location            = "eastus"
  sku_name            = "standard"

  # RBAC for modern access control
  enable_rbac_authorization = true

  # Deployment integration
  enabled_for_template_deployment = true

  # Security
  public_network_access_enabled = false
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true

  tags = {
    Environment = "Production"
    Application = "MyApp"
  }
}

# Application identity gets secrets access
resource "azurerm_role_assignment" "app_secrets" {
  scope                = module.keyvault_app.kv_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.myapp.principal_id
}

# Store application secrets
resource "azurerm_key_vault_secret" "db_connection" {
  name         = "database-connection-string"
  value        = "Server=tcp:myserver.database.windows.net,1433;..."
  key_vault_id = module.keyvault_app.kv_id

  depends_on = [azurerm_role_assignment.app_secrets]
}
```

## Variable Reference

### Required Variables

| Variable | Type | Description |
|----------|------|-------------|
| `key_vault_name` | string | Name of the Key Vault (globally unique, 3-24 chars) |
| `resource_group_name` | string | Resource group name |
| `location` | string | Azure region |

### Optional Variables

#### Basic Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `sku_name` | string | "standard" | SKU (standard, premium for HSM) |

#### Security Settings

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `public_network_access_enabled` | bool | false | Allow public network access |
| `soft_delete_retention_days` | number | 90 | Soft delete retention (7-90 days) |
| `purge_protection_enabled` | bool | true | Prevent permanent deletion |

#### Deployment Integration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `enabled_for_disk_encryption` | bool | false | Allow Azure Disk Encryption access |
| `enabled_for_deployment` | bool | false | Allow Azure VMs to retrieve certificates |
| `enabled_for_template_deployment` | bool | false | Allow ARM templates to retrieve secrets |

#### Authorization

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `enable_rbac_authorization` | bool | false | Use Azure RBAC (recommended) |
| `access_policies` | list(object) | [] | Access policies (when RBAC disabled) |
| `tenant_id` | string | auto | Azure AD Tenant ID |

#### Network ACLs

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `network_acls_enabled` | bool | false | Enable network ACLs |
| `network_acls_bypass` | string | "AzureServices" | Services that bypass ACLs |
| `network_acls_default_action` | string | "Deny" | Default action (Allow, Deny) |
| `network_acls_ip_rules` | list(string) | [] | Allowed IP addresses/CIDR blocks |
| `network_acls_subnet_ids` | list(string) | [] | Allowed subnet IDs |

## Outputs

| Output | Description |
|--------|-------------|
| `kv_id` | The ID of the Key Vault |
| `kv_name` | The name of the Key Vault |
| `kv_uri` | The URI of the Key Vault |
| `kv_tenant_id` | The Tenant ID of the Key Vault |
| `kv_resource_group_name` | The resource group name |

## RBAC vs Access Policies

### Azure RBAC (Recommended)

**Advantages:**
- Modern, scalable authorization
- Consistent with other Azure services
- Granular role assignments
- Better for large teams

**Roles:**
- `Key Vault Administrator` - Full management
- `Key Vault Secrets User` - Read secrets
- `Key Vault Secrets Officer` - Manage secrets
- `Key Vault Crypto Service Encryption User` - For CMK encryption

**When to Use:**
- New deployments
- Large organizations
- Integration with Azure AD PIM
- Need for granular permissions

### Access Policies (Legacy)

**Advantages:**
- Simple for small teams
- Familiar to existing users
- All permissions in one place

**When to Use:**
- Existing deployments
- Small teams
- Specific legacy requirements

## Best Practices

### Security

1. **Use RBAC**: Enable `enable_rbac_authorization = true` for new deployments
2. **Disable Public Access**: Set `public_network_access_enabled = false`
3. **Enable Purge Protection**: Keep `purge_protection_enabled = true` for production
4. **Network ACLs**: Restrict access to specific IPs and subnets
5. **Premium SKU**: Use for HSM-backed keys and compliance requirements

### Data Protection

1. **Soft Delete**: Always enabled, set appropriate retention days
2. **Purge Protection**: Enable for production to prevent accidental deletion
3. **Backup**: Regularly backup keys, secrets, and certificates
4. **Key Rotation**: Implement automated key rotation policies

### Naming Convention

```
kv-<environment>-<purpose>-<region>-<sequence>

Examples:
- kv-prod-app-eus-001
- kv-dev-diskenc-wus-001
- kv-test-secrets-cus-001
```

## Common Scenarios

### For Application Secrets
- **SKU**: Standard
- **RBAC**: Enabled
- **Public Access**: Disabled
- **Deployment**: Template deployment enabled

### For Disk Encryption
- **SKU**: Premium (HSM)
- **RBAC**: Enabled
- **Disk Encryption**: Enabled
- **Purge Protection**: Required

### For Certificate Management
- **SKU**: Standard or Premium
- **RBAC**: Enabled
- **Deployment**: VM deployment enabled
- **Soft Delete**: 90 days

## Troubleshooting

### Access Denied Errors

**Problem**: "The user, group or application does not have access"

**Solutions:**
1. For RBAC: Check role assignments with `az role assignment list`
2. For Access Policies: Verify object_id in access policies
3. Wait 10-15 minutes for RBAC propagation
4. Ensure principal has been granted access before accessing secrets

### Network Access Issues

**Problem**: Cannot access Key Vault from application

**Solutions:**
1. Check `public_network_access_enabled` setting
2. Verify IP address is in `network_acls_ip_rules`
3. Ensure subnet has service endpoint for Microsoft.KeyVault
4. Use Private Endpoint for fully private access

### Purge Protection Cannot Be Disabled

**Problem**: Cannot disable purge protection

**Solution**: This is by design. Once enabled, purge protection cannot be disabled. This is a security feature to prevent accidental data loss.

## Complete Example

```hcl
# Complete production-ready Key Vault
data "azurerm_client_config" "current" {}

module "keyvault_complete" {
  source = "./modules/Key-Vaults"

  # Basic Configuration
  key_vault_name      = "kv-prod-complete-001"
  resource_group_name = "rg-security-prod"
  location            = "eastus"
  sku_name            = "premium"  # HSM for compliance

  # Modern RBAC Authorization
  enable_rbac_authorization = true

  # Security Settings
  public_network_access_enabled = false
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true

  # Deployment Integration
  enabled_for_disk_encryption     = true
  enabled_for_deployment          = false  # VMs don't need cert access
  enabled_for_template_deployment = true

  # Network ACLs
  network_acls_enabled        = true
  network_acls_default_action = "Deny"
  network_acls_bypass         = "AzureServices"
  network_acls_ip_rules       = ["203.0.113.0/24"]
  network_acls_subnet_ids     = [
    azurerm_subnet.app.id,
    azurerm_subnet.aks.id
  ]

  tags = {
    Environment         = "Production"
    ManagedBy          = "Terraform"
    SecurityLevel      = "High"
    DataClassification = "Confidential"
  }
}

# Grant administrator access
resource "azurerm_role_assignment" "admin" {
  scope                = module.keyvault_complete.kv_id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Application secrets access
resource "azurerm_role_assignment" "app_secrets" {
  scope                = module.keyvault_complete.kv_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

# Disk encryption access
resource "azurerm_role_assignment" "des_crypto" {
  scope                = module.keyvault_complete.kv_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_disk_encryption_set.main.identity[0].principal_id
}

# Output
output "key_vault_uri" {
  value = module.keyvault_complete.kv_uri
}
```

## Additional Resources

- [Azure Key Vault Documentation](https://docs.microsoft.com/azure/key-vault/)
- [RBAC vs Access Policies](https://docs.microsoft.com/azure/key-vault/general/rbac-guide)
- [Network Security](https://docs.microsoft.com/azure/key-vault/general/network-security)
- [Best Practices](https://docs.microsoft.com/azure/key-vault/general/best-practices)
