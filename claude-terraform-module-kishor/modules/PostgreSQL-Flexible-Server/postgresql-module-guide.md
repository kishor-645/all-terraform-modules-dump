# Azure PostgreSQL Flexible Server Module Guide

## Overview

This module creates and manages Azure PostgreSQL Flexible Server with enterprise features including Customer Managed Key (CMK) encryption, High Availability, Azure AD authentication, and private network integration.

## Features

✅ **Customer Managed Key (CMK) Encryption** - Encrypt data and backups with your own keys
✅ **High Availability** - Zone-redundant and same-zone HA options
✅ **Azure AD Authentication** - Modern authentication without passwords
✅ **Private Networking** - Delegated subnet and private DNS integration
✅ **Automated Backups** - Configurable retention and geo-redundancy
✅ **Maintenance Windows** - Schedule maintenance for minimal impact

## Module Files

```
modules/PostgreSQL-Flexible-Server/
├── main.tf       # PostgreSQL server and AD admin resources
├── variables.tf  # Input variables
└── output.tf    # Output values
```

## Usage Examples

### Example 1: Basic PostgreSQL Server

```hcl
module "postgres_basic" {
  source = "./modules/PostgreSQL-Flexible-Server"

  server_name         = "psql-prod-app-eus-001"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
  postgresql_version  = "16"
  sku_name            = "B_Standard_B1ms"  # Burstable for dev/test

  # Admin credentials (for password auth)
  admin_username = "psqladmin"
  admin_password = var.admin_password  # From Key Vault or variable

  # Authentication
  password_auth_enabled         = true
  active_directory_auth_enabled = false

  # Storage
  storage_mb = 32768  # 32 GB

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

### Example 2: PostgreSQL with Azure AD Authentication (Recommended)

```hcl
data "azurerm_client_config" "current" {}

module "postgres_aad" {
  source = "./modules/PostgreSQL-Flexible-Server"

  server_name         = "psql-prod-aad-eus-001"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
  postgresql_version  = "16"
  sku_name            = "GP_Standard_D2s_v3"  # General Purpose

  # Azure AD Only (no password authentication)
  password_auth_enabled         = false
  active_directory_auth_enabled = true
  tenant_id                     = data.azurerm_client_config.current.tenant_id

  # Azure AD Administrator
  ad_admin_object_id      = "00000000-0000-0000-0000-000000000000"  # Group object ID
  ad_admin_principal_name = "DBA-Team"
  ad_admin_principal_type = "Group"

  # Storage
  storage_mb = 131072  # 128 GB

  # Backup
  backup_retention_days = 14

  tags = {
    Environment    = "Production"
    Authentication = "AzureAD"
  }
}
```

### Example 3: Private PostgreSQL with CMK Encryption

```hcl
# Prerequisites: User Assigned Identity
resource "azurerm_user_assigned_identity" "postgres" {
  name                = "id-postgres-cmk"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
}

# Grant Key Vault access
resource "azurerm_role_assignment" "postgres_kv" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.postgres.principal_id
}

# PostgreSQL with CMK
module "postgres_cmk" {
  source = "./modules/PostgreSQL-Flexible-Server"

  server_name         = "psql-prod-cmk-eus-001"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
  postgresql_version  = "16"
  sku_name            = "GP_Standard_D4s_v3"

  # Private Network
  delegated_subnet_id = azurerm_subnet.postgres.id
  private_dns_zone_id = azurerm_private_dns_zone.postgres.id
  public_network_access_enabled = false

  # Azure AD Authentication
  password_auth_enabled         = false
  active_directory_auth_enabled = true
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  ad_admin_object_id            = "00000000-0000-0000-0000-000000000000"
  ad_admin_principal_name       = "DBA-Team"
  ad_admin_principal_type       = "Group"

  # CMK Encryption
  cmk_enabled                          = true
  cmk_key_vault_key_id                 = azurerm_key_vault_key.postgres.id
  cmk_primary_user_assigned_identity_id = azurerm_user_assigned_identity.postgres.id

  # Storage
  storage_mb   = 262144  # 256 GB
  storage_tier = "P30"

  # Backup
  backup_retention_days        = 30
  geo_redundant_backup_enabled = true

  tags = {
    Environment = "Production"
    Security    = "CMK"
  }
}

# Required: Delegated Subnet
resource "azurerm_subnet" "postgres" {
  name                 = "subnet-postgres"
  resource_group_name  = "rg-network-prod"
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.5.0/24"]

  delegation {
    name = "postgres-delegation"
    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action"
      ]
    }
  }
}

# Required: Private DNS Zone
resource "azurerm_private_dns_zone" "postgres" {
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = "rg-network-prod"
}

resource "azurerm_private_dns_zone_virtual_network_link" "postgres" {
  name                  = "postgres-dns-link"
  resource_group_name   = "rg-network-prod"
  private_dns_zone_name = azurerm_private_dns_zone.postgres.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
}
```

### Example 4: High Availability PostgreSQL

```hcl
module "postgres_ha" {
  source = "./modules/PostgreSQL-Flexible-Server"

  server_name         = "psql-prod-ha-eus-001"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
  postgresql_version  = "16"
  sku_name            = "GP_Standard_D4s_v3"  # Minimum for HA

  # Primary zone
  zone = "1"

  # High Availability
  high_availability_enabled = true
  high_availability_mode    = "ZoneRedundant"
  standby_availability_zone = "2"

  # Private Network
  delegated_subnet_id           = azurerm_subnet.postgres.id
  private_dns_zone_id           = azurerm_private_dns_zone.postgres.id
  public_network_access_enabled = false

  # Azure AD Authentication
  password_auth_enabled         = false
  active_directory_auth_enabled = true
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  ad_admin_object_id            = "00000000-0000-0000-0000-000000000000"
  ad_admin_principal_name       = "DBA-Team"

  # Storage
  storage_mb        = 262144  # 256 GB
  auto_grow_enabled = true

  # Backup
  backup_retention_days        = 35  # Maximum
  geo_redundant_backup_enabled = true

  tags = {
    Environment = "Production"
    HA          = "ZoneRedundant"
  }
}
```

### Example 5: PostgreSQL with Maintenance Window

```hcl
module "postgres_maintenance" {
  source = "./modules/PostgreSQL-Flexible-Server"

  server_name         = "psql-prod-maint-eus-001"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
  postgresql_version  = "16"
  sku_name            = "GP_Standard_D2s_v3"

  # Authentication
  admin_username                = "psqladmin"
  admin_password                = var.admin_password
  password_auth_enabled         = true
  active_directory_auth_enabled = false

  # Storage
  storage_mb = 65536  # 64 GB

  # Backup
  backup_retention_days = 7

  # Maintenance Window (Sunday 2 AM)
  maintenance_window_enabled       = true
  maintenance_window_day_of_week   = 0  # Sunday
  maintenance_window_start_hour    = 2
  maintenance_window_start_minute  = 0

  tags = {
    Environment = "Production"
  }
}
```

## Variable Reference

### Required Variables

| Variable | Type | Description |
|----------|------|-------------|
| `server_name` | string | Name of the PostgreSQL server |
| `resource_group_name` | string | Resource group name |
| `location` | string | Azure region |
| `sku_name` | string | SKU (e.g., GP_Standard_D2s_v3) |

### Optional Variables

#### Basic Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `postgresql_version` | string | "16" | PostgreSQL version (11, 12, 13, 14, 15, 16) |

#### Admin Credentials

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `admin_username` | string | null | Admin username (required if password_auth_enabled) |
| `admin_password` | string | null | Admin password (required if password_auth_enabled) |

#### Network Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `delegated_subnet_id` | string | null | Delegated subnet ID for private access |
| `private_dns_zone_id` | string | null | Private DNS zone ID |
| `public_network_access_enabled` | bool | false | Allow public network access |
| `zone` | string | null | Availability zone (1, 2, or 3) |

#### Storage Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `storage_mb` | number | 32768 | Storage size in MB (32GB-32TB) |
| `storage_tier` | string | "P30" | Storage tier (P4-P80) |
| `auto_grow_enabled` | bool | true | Enable storage auto-grow |

#### Backup Configuration

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `backup_retention_days` | number | 7 | Backup retention (7-35 days) |
| `geo_redundant_backup_enabled` | bool | false | Enable geo-redundant backups |

#### High Availability

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `high_availability_enabled` | bool | false | Enable high availability |
| `high_availability_mode` | string | "ZoneRedundant" | HA mode (ZoneRedundant, SameZone) |
| `standby_availability_zone` | string | null | Standby zone (required for ZoneRedundant) |

#### CMK Encryption

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `cmk_enabled` | bool | false | Enable CMK encryption |
| `cmk_key_vault_key_id` | string | null | Key Vault Key ID |
| `cmk_primary_user_assigned_identity_id` | string | null | User Assigned Identity ID |
| `cmk_geo_backup_key_vault_key_id` | string | null | Geo backup Key ID (optional) |
| `cmk_geo_backup_user_assigned_identity_id` | string | null | Geo backup Identity ID (optional) |

#### Authentication

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `active_directory_auth_enabled` | bool | true | Enable Azure AD auth |
| `password_auth_enabled` | bool | false | Enable password auth |
| `tenant_id` | string | null | Azure AD Tenant ID |
| `ad_admin_object_id` | string | null | AD admin object ID |
| `ad_admin_principal_name` | string | null | AD admin principal name |
| `ad_admin_principal_type` | string | "Group" | AD admin type (User, Group, ServicePrincipal) |

#### Maintenance Window

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `maintenance_window_enabled` | bool | false | Enable custom maintenance window |
| `maintenance_window_day_of_week` | number | 0 | Day (0=Sunday, 6=Saturday) |
| `maintenance_window_start_hour` | number | 0 | Start hour (0-23) |
| `maintenance_window_start_minute` | number | 0 | Start minute (0 or 30) |

## Outputs

| Output | Description |
|--------|-------------|
| `postgresql_flexible_server_id` | The ID of the PostgreSQL server |
| `postgresql_flexible_server_name` | The name of the PostgreSQL server |
| `postgresql_flexible_server_fqdn` | The FQDN of the PostgreSQL server |
| `postgresql_flexible_server_public_network_access_enabled` | Public access status |

## SKU Guide

### Burstable (B-series) - Dev/Test

```
B_Standard_B1ms   - 1 vCore, 2 GB RAM
B_Standard_B2s    - 2 vCore, 4 GB RAM
B_Standard_B2ms   - 2 vCore, 8 GB RAM
```

### General Purpose (GP-series) - Production

```
GP_Standard_D2s_v3  - 2 vCore, 8 GB RAM
GP_Standard_D4s_v3  - 4 vCore, 16 GB RAM
GP_Standard_D8s_v3  - 8 vCore, 32 GB RAM
GP_Standard_D16s_v3 - 16 vCore, 64 GB RAM
```

### Memory Optimized (MO-series) - Large Databases

```
MO_Standard_E2s_v3  - 2 vCore, 16 GB RAM
MO_Standard_E4s_v3  - 4 vCore, 32 GB RAM
MO_Standard_E8s_v3  - 8 vCore, 64 GB RAM
MO_Standard_E16s_v3 - 16 vCore, 128 GB RAM
```

## CMK Implementation Guide

### Prerequisites

1. **Key Vault** with purge protection enabled
2. **Key Vault Key** (RSA 2048 or higher)
3. **User Assigned Identity**
4. **Permissions**: Identity needs `Key Vault Crypto Service Encryption User` role

### Step-by-Step CMK Setup

```hcl
# Step 1: Create User Assigned Identity
resource "azurerm_user_assigned_identity" "postgres" {
  name                = "id-postgres-encryption"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
}

# Step 2: Grant Identity Access to Key Vault
resource "azurerm_role_assignment" "postgres_kv" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.postgres.principal_id
}

# Step 3: Create PostgreSQL with CMK
module "postgres" {
  source = "./modules/PostgreSQL-Flexible-Server"

  server_name         = "psql-prod-cmk-001"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
  postgresql_version  = "16"
  sku_name            = "GP_Standard_D4s_v3"

  # CMK Encryption
  cmk_enabled                          = true
  cmk_key_vault_key_id                 = azurerm_key_vault_key.postgres.id
  cmk_primary_user_assigned_identity_id = azurerm_user_assigned_identity.postgres.id

  # For geo-redundant backups, provide geo backup key
  geo_redundant_backup_enabled         = true
  cmk_geo_backup_key_vault_key_id      = azurerm_key_vault_key.postgres_geo.id
  cmk_geo_backup_user_assigned_identity_id = azurerm_user_assigned_identity.postgres.id
}
```

## Best Practices

### Security

1. **Use Azure AD**: Enable `active_directory_auth_enabled = true`
2. **Disable Password Auth**: Set `password_auth_enabled = false`
3. **Private Network**: Use delegated subnet and private DNS
4. **Enable CMK**: For sensitive data (compliance requirement)
5. **Restrict Access**: Use firewall rules or private endpoints

### High Availability

1. **Enable HA**: For production workloads
2. **Zone Redundancy**: Use `ZoneRedundant` mode
3. **Geo-Redundant Backups**: Enable for disaster recovery
4. **Maintenance Windows**: Schedule for low-traffic periods

### Performance

1. **Right-Size SKU**: Start with General Purpose, upgrade if needed
2. **Storage Tier**: Use P30 or higher for production
3. **Auto-Grow**: Enable to prevent out-of-space issues
4. **Connection Pooling**: Use PgBouncer or app-level pooling

### Cost Optimization

1. **Burstable SKUs**: Use for dev/test workloads
2. **Auto-Grow**: Avoid over-provisioning storage
3. **Backup Retention**: 7-14 days for most workloads
4. **Stop/Start**: Stop server during non-business hours (dev/test)

### Naming Convention

```
psql-<environment>-<app>-<region>-<sequence>

Examples:
- psql-prod-app-eus-001
- psql-dev-test-wus-001
- psql-stage-api-cus-001
```

## Connection Strings

### Azure AD Authentication (Recommended)

```bash
# Using Azure CLI authentication
psql "host=psql-prod-aad-eus-001.postgres.database.azure.com \
     port=5432 \
     dbname=mydb \
     user=myuser@tenant.onmicrosoft.com \
     sslmode=require"

# Environment variable
export PGPASSWORD=$(az account get-access-token --resource-type oss-rdbms --query accessToken -o tsv)
```

### Password Authentication

```bash
# Connection string
psql "host=psql-prod-app-eus-001.postgres.database.azure.com \
     port=5432 \
     dbname=mydb \
     user=psqladmin \
     password=<password> \
     sslmode=require"

# Using environment variables
export PGHOST=psql-prod-app-eus-001.postgres.database.azure.com
export PGPORT=5432
export PGDATABASE=mydb
export PGUSER=psqladmin
export PGPASSWORD=<password>
export PGSSLMODE=require
psql
```

## Troubleshooting

### Connection Issues

**Problem**: Cannot connect to PostgreSQL server

**Solutions:**
1. Check `public_network_access_enabled` setting
2. Verify firewall rules (if using public access)
3. Ensure client is in allowed subnet (if using private access)
4. Check SSL/TLS configuration (`sslmode=require`)

### Authentication Issues

**Problem**: Authentication failed

**Solutions:**
```bash
# For Azure AD, get token
az account get-access-token --resource-type oss-rdbms

# Check AD admin configuration
az postgres flexible-server ad-admin list \
  --resource-group rg-database-prod \
  --server-name psql-prod-aad-eus-001
```

### Performance Issues

**Problem**: Slow query performance

**Solutions:**
1. Upgrade to higher SKU (more vCores)
2. Upgrade storage tier (P40, P50 for better IOPS)
3. Enable query performance insights
4. Check for missing indexes

### CMK Issues

**Problem**: CMK encryption fails

**Solutions:**
1. Verify identity has Key Vault access
2. Check key is enabled and not expired
3. Ensure purge protection is enabled on Key Vault
4. Verify key is RSA 2048 or higher

## Complete Example

```hcl
# Complete production-ready PostgreSQL
data "azurerm_client_config" "current" {}

# User Assigned Identity for CMK
resource "azurerm_user_assigned_identity" "postgres" {
  name                = "id-postgres-prod"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
}

# Grant Key Vault access
resource "azurerm_role_assignment" "postgres_kv" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.postgres.principal_id
}

# PostgreSQL Flexible Server
module "postgres_complete" {
  source = "./modules/PostgreSQL-Flexible-Server"

  # Basic Configuration
  server_name         = "psql-prod-complete-001"
  resource_group_name = "rg-database-prod"
  location            = "eastus"
  postgresql_version  = "16"
  sku_name            = "GP_Standard_D4s_v3"
  zone                = "1"

  # Private Network
  delegated_subnet_id           = azurerm_subnet.postgres.id
  private_dns_zone_id           = azurerm_private_dns_zone.postgres.id
  public_network_access_enabled = false

  # Azure AD Authentication Only
  password_auth_enabled         = false
  active_directory_auth_enabled = true
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  ad_admin_object_id            = "00000000-0000-0000-0000-000000000000"
  ad_admin_principal_name       = "DBA-Team"
  ad_admin_principal_type       = "Group"

  # High Availability
  high_availability_enabled = true
  high_availability_mode    = "ZoneRedundant"
  standby_availability_zone = "2"

  # Storage
  storage_mb        = 262144  # 256 GB
  storage_tier      = "P30"
  auto_grow_enabled = true

  # Backup
  backup_retention_days        = 30
  geo_redundant_backup_enabled = true

  # CMK Encryption
  cmk_enabled                          = true
  cmk_key_vault_key_id                 = azurerm_key_vault_key.postgres.id
  cmk_primary_user_assigned_identity_id = azurerm_user_assigned_identity.postgres.id
  cmk_geo_backup_key_vault_key_id      = azurerm_key_vault_key.postgres_geo.id
  cmk_geo_backup_user_assigned_identity_id = azurerm_user_assigned_identity.postgres.id

  # Maintenance Window (Sunday 2 AM)
  maintenance_window_enabled      = true
  maintenance_window_day_of_week  = 0
  maintenance_window_start_hour   = 2
  maintenance_window_start_minute = 0

  tags = {
    Environment         = "Production"
    ManagedBy          = "Terraform"
    SecurityLevel      = "High"
    DataClassification = "Confidential"
    HA                 = "ZoneRedundant"
    Encryption         = "CMK"
  }
}

# Output
output "postgres_fqdn" {
  value = module.postgres_complete.postgresql_flexible_server_fqdn
}
```

## Additional Resources

- [PostgreSQL Flexible Server Documentation](https://docs.microsoft.com/azure/postgresql/flexible-server/)
- [CMK Encryption](https://docs.microsoft.com/azure/postgresql/flexible-server/concepts-data-encryption)
- [Azure AD Authentication](https://docs.microsoft.com/azure/postgresql/flexible-server/concepts-azure-ad-authentication)
- [High Availability](https://docs.microsoft.com/azure/postgresql/flexible-server/concepts-high-availability)
