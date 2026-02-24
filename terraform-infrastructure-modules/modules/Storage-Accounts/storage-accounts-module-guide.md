# Azure Storage Account Module Guide

## Overview

This module creates and manages Azure Storage Accounts with enterprise-grade security features including Customer Managed Key (CMK) encryption, network controls, and advanced blob properties.

## Features

✅ **Customer Managed Key (CMK) Encryption** - Encrypt data with your own keys
✅ **Network Security** - Control public access, firewall rules, and TLS versions
✅ **Blob Advanced Features** - Versioning, change feed, soft delete
✅ **Flexible Configuration** - Support for all account kinds and replication types
✅ **Security by Default** - Public access disabled, HTTPS enforced, TLS 1.2 minimum

## Module Files

```
modules/Storage-Accounts/
├── storage_accounts.tf    # Main storage account resource
├── variables.tf           # Input variables
└── output.tf             # Output values
```

## Usage Examples

### Example 1: Basic Storage Account (Secure Defaults)

```hcl
module "storage_basic" {
  source = "./modules/Storage-Accounts"

  storage_account_name = "stproddataeastus001"
  resource_group_name  = "rg-storage-prod"
  location             = "eastus"
  account_tier         = "Standard"
  account_replication_type = "LRS"

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

**What you get:**
- StorageV2 account
- Public access disabled
- HTTPS-only traffic
- TLS 1.2 minimum
- 7-day blob soft delete
- 7-day container soft delete

### Example 2: Storage Account with CMK Encryption

```hcl
# Prerequisites: User Assigned Identity
resource "azurerm_user_assigned_identity" "storage" {
  name                = "id-storage-cmk"
  resource_group_name = "rg-storage-prod"
  location            = "eastus"
}

# Grant identity access to Key Vault (via RBAC or Access Policy)
resource "azurerm_role_assignment" "storage_kv" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.storage.principal_id
}

# Storage Account with CMK
module "storage_cmk" {
  source = "./modules/Storage-Accounts"

  storage_account_name = "stprodcmkeastus001"
  resource_group_name  = "rg-storage-prod"
  location             = "eastus"
  account_tier         = "Standard"
  account_replication_type = "GRS"

  # Enable CMK Encryption
  cmk_enabled                   = true
  cmk_key_vault_key_id          = azurerm_key_vault_key.storage.id
  cmk_user_assigned_identity_id = azurerm_user_assigned_identity.storage.id

  # Enhanced security
  infrastructure_encryption_enabled = true
  public_network_access_enabled     = false

  tags = {
    Environment = "Production"
    Encryption  = "CMK"
  }
}
```

### Example 3: Premium Storage with Advanced Features

```hcl
module "storage_premium" {
  source = "./modules/Storage-Accounts"

  storage_account_name = "stprodpremium001"
  resource_group_name  = "rg-storage-prod"
  location             = "eastus"

  # Premium storage
  account_tier             = "Premium"
  account_replication_type = "ZRS"
  account_kind             = "BlockBlobStorage"

  # Security settings
  public_network_access_enabled = false
  https_traffic_only_enabled    = true
  min_tls_version               = "TLS1_2"
  shared_access_key_enabled     = false  # Use Azure AD only

  # Advanced blob features
  blob_versioning_enabled   = true
  blob_change_feed_enabled  = true
  blob_delete_retention_days      = 30
  container_delete_retention_days = 30

  tags = {
    Environment = "Production"
    Tier        = "Premium"
  }
}
```

### Example 4: Storage with Network Rules (Firewall)

```hcl
module "storage_network_rules" {
  source = "./modules/Storage-Accounts"

  storage_account_name = "stprodsecure001"
  resource_group_name  = "rg-storage-prod"
  location             = "eastus"
  account_tier         = "Standard"
  account_replication_type = "RAGRS"

  # Disable public access
  public_network_access_enabled   = false
  allow_nested_items_to_be_public = false

  # Note: Network rules are configured via separate resource
  # This module creates the storage account with public access disabled

  tags = {
    Environment = "Production"
    Security    = "NetworkRestricted"
  }
}

# Add network rules separately
resource "azurerm_storage_account_network_rules" "rules" {
  storage_account_id = module.storage_network_rules.storage_account_id

  default_action             = "Deny"
  bypass                     = ["AzureServices"]
  ip_rules                   = ["203.0.113.0/24"]
  virtual_network_subnet_ids = [azurerm_subnet.app.id]
}
```

### Example 5: Data Lake Gen2 Storage

```hcl
module "storage_datalake" {
  source = "./modules/Storage-Accounts"

  storage_account_name = "stdatalakeprod001"
  resource_group_name  = "rg-datalake-prod"
  location             = "eastus"

  account_tier             = "Standard"
  account_replication_type = "RAGRS"
  account_kind             = "StorageV2"

  # Security
  public_network_access_enabled = false
  https_traffic_only_enabled    = true

  # Data Lake features (enable via separate resource)
  # is_hns_enabled = true  # Configure outside module if needed

  # Retention
  blob_delete_retention_days      = 90
  container_delete_retention_days = 90

  tags = {
    Environment = "Production"
    Purpose     = "DataLake"
  }
}
```

## Variable Reference

### Required Variables

| Variable | Type | Description |
|----------|------|-------------|
| `storage_account_name` | string | Name of the storage account (globally unique, 3-24 chars) |
| `resource_group_name` | string | Resource group name |
| `location` | string | Azure region |

### Optional Variables

#### Basic Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `account_tier` | string | "Standard" | Performance tier (Standard, Premium) |
| `account_replication_type` | string | "LRS" | Replication type (LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS) |
| `account_kind` | string | "StorageV2" | Account kind (StorageV2, BlobStorage, BlockBlobStorage, FileStorage) |

#### Security Settings

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `public_network_access_enabled` | bool | false | Allow public network access |
| `https_traffic_only_enabled` | bool | true | Force HTTPS-only traffic |
| `min_tls_version` | string | "TLS1_2" | Minimum TLS version |
| `shared_access_key_enabled` | bool | true | Allow shared access key authorization |
| `allow_nested_items_to_be_public` | bool | false | Allow public blob containers |
| `infrastructure_encryption_enabled` | bool | false | Enable double encryption |

#### CMK Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `cmk_enabled` | bool | false | Enable Customer Managed Key encryption |
| `cmk_key_vault_key_id` | string | null | Key Vault Key ID for CMK |
| `cmk_user_assigned_identity_id` | string | null | User Assigned Identity ID |
| `cmk_key_version` | string | null | Key version (optional, uses latest if not specified) |

#### Blob Properties

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `blob_delete_retention_days` | number | 7 | Days to retain deleted blobs |
| `container_delete_retention_days` | number | 7 | Days to retain deleted containers |
| `blob_versioning_enabled` | bool | false | Enable blob versioning |
| `blob_change_feed_enabled` | bool | false | Enable blob change feed |

## Outputs

| Output | Description |
|--------|-------------|
| `storage_account_id` | The ID of the storage account |

## CMK Implementation Guide

### Prerequisites

1. **Key Vault** with purge protection enabled
2. **Key Vault Key** (RSA 2048 or higher)
3. **User Assigned Identity**
4. **Permissions**: Identity needs `Key Vault Crypto Service Encryption User` role

### Step-by-Step CMK Setup

```hcl
# Step 1: Create User Assigned Identity
resource "azurerm_user_assigned_identity" "storage" {
  name                = "id-storage-encryption"
  resource_group_name = "rg-storage-prod"
  location            = "eastus"
}

# Step 2: Grant Key Vault Access (RBAC method)
resource "azurerm_role_assignment" "storage_kv_crypto" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.storage.principal_id
}

# Step 3: Create Storage Account with CMK
module "storage" {
  source = "./modules/Storage-Accounts"

  storage_account_name = "stcmkprod001"
  resource_group_name  = "rg-storage-prod"
  location             = "eastus"

  cmk_enabled                   = true
  cmk_key_vault_key_id          = azurerm_key_vault_key.storage.id
  cmk_user_assigned_identity_id = azurerm_user_assigned_identity.storage.id

  # Enable infrastructure encryption for double encryption
  infrastructure_encryption_enabled = true
}
```

## Best Practices

### Security

1. **Disable Public Access**: Always set `public_network_access_enabled = false` for production
2. **Enforce HTTPS**: Keep `https_traffic_only_enabled = true`
3. **Disable Shared Keys**: Set `shared_access_key_enabled = false` and use Azure AD
4. **Enable CMK**: Use customer-managed keys for sensitive data
5. **Infrastructure Encryption**: Enable for double encryption (CMK + Microsoft-managed)

### Data Protection

1. **Enable Soft Delete**: Set appropriate retention days
2. **Enable Versioning**: For critical data, enable blob versioning
3. **Geo-Redundancy**: Use GRS/RAGRS for business-critical data
4. **Container Retention**: Enable container soft delete

### Naming Convention

```
st<subscription><environment><region><sequence>
st = storage account prefix
subscription = prod, dev, test
environment = app name or service
region = eastus, westus, etc.
sequence = 001, 002, etc.

Examples:
- stprodappeastus001
- stdevdatawestus001
```

## Common Scenarios

### For Web Applications
- **Tier**: Standard
- **Replication**: LRS or ZRS
- **Kind**: StorageV2
- **Public Access**: Disabled (use Private Endpoint)
- **CMK**: Optional

### For Data Lakes
- **Tier**: Standard
- **Replication**: GRS or RAGRS
- **Kind**: StorageV2
- **Versioning**: Enabled
- **CMK**: Recommended

### For VM Disks (Premium)
- **Tier**: Premium
- **Replication**: LRS or ZRS
- **Kind**: BlockBlobStorage or PageBlobStorage
- **CMK**: Recommended for compliance

### For Backups
- **Tier**: Standard
- **Replication**: RAGRS
- **Kind**: StorageV2
- **Retention**: 90+ days
- **CMK**: Recommended

## Troubleshooting

### CMK Encryption Issues

**Problem**: Storage account creation fails with CMK enabled

**Solutions**:
1. Verify identity has `Key Vault Crypto Service Encryption User` role
2. Ensure Key Vault has purge protection enabled
3. Check that key is RSA 2048 or higher
4. Verify identity has been granted access before creating storage

### Network Access Issues

**Problem**: Cannot access storage account

**Solutions**:
1. Check `public_network_access_enabled` setting
2. Verify network rules if using firewall
3. Ensure `bypass = ["AzureServices"]` if accessing from Azure services
4. Use Private Endpoint for fully private access

### Performance Issues

**Problem**: Slow storage performance

**Solutions**:
1. Upgrade to Premium tier for high IOPS workloads
2. Use ZRS or LRS for lower latency
3. Enable static website hosting for static content
4. Consider using Azure CDN

## Migration Notes

### Upgrading from v3.x to v4.x Provider

**Changes**:
- New variable `account_kind` (defaults to StorageV2)
- Enhanced security defaults
- CMK configuration structure updated

**Migration Steps**:
1. Update provider version
2. Add `account_kind = "StorageV2"` to existing deployments
3. Review security defaults (public access, TLS version)
4. Test in non-production first

## Complete Example

```hcl
# Complete production-ready storage account
module "storage_complete" {
  source = "./modules/Storage-Accounts"

  # Basic Configuration
  storage_account_name     = "stprodcompleteeus001"
  resource_group_name      = "rg-storage-prod"
  location                 = "eastus"
  account_tier             = "Standard"
  account_replication_type = "RAGRS"
  account_kind             = "StorageV2"

  # Security Settings
  public_network_access_enabled     = false
  https_traffic_only_enabled        = true
  min_tls_version                   = "TLS1_2"
  shared_access_key_enabled         = false  # Azure AD only
  allow_nested_items_to_be_public   = false
  infrastructure_encryption_enabled = true

  # CMK Encryption
  cmk_enabled                   = true
  cmk_key_vault_key_id          = azurerm_key_vault_key.storage.id
  cmk_user_assigned_identity_id = azurerm_user_assigned_identity.storage.id

  # Blob Properties
  blob_delete_retention_days      = 30
  container_delete_retention_days = 30
  blob_versioning_enabled         = true
  blob_change_feed_enabled        = true

  tags = {
    Environment         = "Production"
    ManagedBy          = "Terraform"
    SecurityLevel      = "High"
    DataClassification = "Confidential"
    Encryption         = "CMK"
  }
}

# Output storage account ID
output "storage_id" {
  value = module.storage_complete.storage_account_id
}
```

## Additional Resources

- [Azure Storage Documentation](https://docs.microsoft.com/azure/storage/)
- [Customer-Managed Keys](https://docs.microsoft.com/azure/storage/common/customer-managed-keys-overview)
- [Storage Security Guide](https://docs.microsoft.com/azure/storage/common/storage-security-guide)
- [Blob Versioning](https://docs.microsoft.com/azure/storage/blobs/versioning-overview)
