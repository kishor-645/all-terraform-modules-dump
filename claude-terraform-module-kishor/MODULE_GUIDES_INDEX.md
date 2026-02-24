# Terraform Modules Documentation Index

This directory contains comprehensive guides for all Terraform modules. Each guide includes usage examples, variable references, and best practices.

## Available Module Guides

### Infrastructure Modules

1. **[Storage Accounts](./modules/Storage-Accounts/storage-accounts-module-guide.md)**
   - Customer Managed Key (CMK) encryption
   - Network security and access control
   - Blob versioning and lifecycle management
   - Multiple SKU tiers and replication options

2. **[Key Vaults](./modules/Key-Vaults/key-vault-module-guide.md)**
   - Azure RBAC vs Access Policies
   - Network ACLs and private endpoints
   - Disk encryption and deployment integration
   - Soft delete and purge protection

3. **[Azure Container Registry](./modules/Azure-Container-Registries/acr-module-guide.md)**
   - CMK encryption (Premium SKU)
   - Network rules and private endpoints
   - Content trust and retention policies
   - AKS integration examples

4. **[PostgreSQL Flexible Server](./modules/PostgreSQL-Flexible-Server/postgresql-module-guide.md)**
   - CMK encryption for data and backups
   - High Availability (Zone-redundant)
   - Azure AD authentication
   - Private networking and delegated subnets

5. **[Azure Firewall](./modules/Azure-Firewall/azurefirewall-module-guide.md)**
   - Firewall policies and rule collections
   - TLS inspection (Premium SKU)
   - IDPS configuration
   - Threat intelligence integration

### Compute Modules

6. **[Linux Virtual Machines](./modules/Linux-Virtual-Machines/)**
   - CMK disk encryption via Disk Encryption Sets
   - Secure boot and vTPM support
   - Managed identities
   - Availability zones and sets

7. **[Windows Virtual Machines](./modules/Windows-Virtual-Machines/)**
   - CMK disk encryption via Disk Encryption Sets  
   - Azure Hybrid Benefit licensing
   - Patch management and hotpatching
   - Secure boot and vTPM support

### Kubernetes Modules

8. **[AKS Private Cluster](./modules/AKS-Private-Cluster/)**
   - Disk encryption set support
   - Private cluster configuration
   - Node pool management
   - Azure Policy and Key Vault integration

### Network Modules

9. **[Virtual Network (VNet)](./modules/Vnet/)**
   - VNet and subnet creation
   - Address space management
   - Service endpoints

10. **[VNet Peering](./modules/Vnet-peering/)**
    - Hub-spoke topology
    - Cross-region peering
    - Gateway transit

11. **[Private DNS Zone](./modules/Private-DNS-Zone/)**
    - Private DNS zones
    - VNet links
    - DNS resolution

12. **[Azure Private Endpoints](./modules/Azure-Private-Endpoints/)**
    - Private endpoint creation
    - DNS integration
    - Subnet delegation

### Other Modules

13. **[Front Door](./modules/Azure-Frontdoor/)**
    - CDN and global load balancing
    - WAF integration
    - Routing rules

14. **[Application Gateway](./modules/App-Gateway/)**
    - Layer 7 load balancing
    - WAF policies
    - SSL termination

15. **[Diagnostic Settings](./modules/Diagnostic-Settings/)**
    - Log Analytics integration
    - Metrics and logs configuration
    - Multi-resource support

16. **[Log Analytics Workspace](./modules/Log-Analytics-Workspace/)**
    - Workspace creation
    - Retention configuration
    - Solutions and saved searches

17. **[Resource Group](./modules/RG/)**
    - Basic resource group creation
    - Tagging standards
    - Location management

## Quick Start Guide

### 1. Choose Your Module
Browse the guides above to find the module you need.

### 2. Review Examples
Each guide contains multiple usage examples from basic to advanced.

### 3. Understand Variables
Check the variable reference tables to understand required and optional inputs.

### 4. Follow Best Practices
Each guide includes security, performance, and cost optimization recommendations.

### 5. Test First
Always test in a development environment before deploying to production.

## Common Patterns

### CMK Encryption Pattern
Many modules support Customer Managed Key (CMK) encryption:
```hcl
# Create User Assigned Identity
resource "azurerm_user_assigned_identity" "cmk" {
  name                = "id-cmk"
  resource_group_name = "rg-security"
  location            = "eastus"
}

# Grant Key Vault access
resource "azurerm_role_assignment" "cmk_kv" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.cmk.principal_id
}

# Use in module
module "resource_with_cmk" {
  source = "./modules/..."

  cmk_enabled                   = true
  cmk_key_vault_key_id          = azurerm_key_vault_key.key.id
  cmk_user_assigned_identity_id = azurerm_user_assigned_identity.cmk.id
}
```

### Private Networking Pattern
Many resources support private endpoints:
```hcl
# Create private endpoint
resource "azurerm_private_endpoint" "resource" {
  name                = "pe-resource"
  resource_group_name = "rg-network"
  location            = "eastus"
  subnet_id           = azurerm_subnet.pe.id

  private_service_connection {
    name                           = "psc-resource"
    private_connection_resource_id = module.resource.id
    is_manual_connection           = false
    subresource_names              = ["<subresource>"]
  }
}
```

### Azure AD Authentication Pattern
Preferred for modern applications:
```hcl
# Enable Azure AD authentication
module "resource" {
  source = "./modules/..."

  active_directory_auth_enabled = true
  password_auth_enabled         = false
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  ad_admin_object_id            = "<group-or-user-object-id>"
}
```

## Module Update Summary

All modules have been optimized for:
- **Terraform** >= 1.10.3
- **AzureRM Provider** ~> 4.51.0

### Key Improvements
✅ Customer Managed Key (CMK) support in 6+ modules
✅ Enhanced security defaults (public access disabled)
✅ Network security features
✅ Modern authentication (Azure AD, RBAC)
✅ Better documentation and examples
✅ Production-ready defaults

## Support and Contributions

### Getting Help
1. Check the module-specific guide
2. Review the main [TERRAFORM_MODULES_OPTIMIZATION_SUMMARY.md](./TERRAFORM_MODULES_OPTIMIZATION_SUMMARY.md)
3. Test in development environment first

### Best Practices Across All Modules
1. **Security First**: Disable public access by default
2. **Use CMK**: For sensitive data (compliance requirement)
3. **Private Networking**: Use private endpoints when possible
4. **Azure AD/RBAC**: Prefer modern authentication methods
5. **Tags**: Always add environment, owner, and purpose tags
6. **Monitoring**: Enable diagnostic settings
7. **High Availability**: Use availability zones for production
8. **Backup**: Configure appropriate retention policies

## Module Maturity Matrix

| Module | CMK Support | Private Endpoint | Azure AD | HA Support | Guide Status |
|--------|-------------|------------------|----------|------------|--------------|
| Storage Accounts | ✅ | ✅ | ✅ | ✅ | Complete |
| Key Vaults | N/A | ✅ | ✅ (RBAC) | ✅ | Complete |
| ACR | ✅ | ✅ | ✅ | ✅ | Complete |
| PostgreSQL | ✅ | ✅ | ✅ | ✅ | Complete |
| Linux VMs | ✅ (DES) | ✅ | ✅ | ✅ | Complete |
| Windows VMs | ✅ (DES) | ✅ | ✅ | ✅ | Complete |
| AKS | ✅ (DES) | ✅ | ✅ | ✅ | Complete |
| Azure Firewall | N/A | ❌ | N/A | ✅ | Complete |

## Version Compatibility

### Terraform Version
- Minimum: 1.10.3
- Recommended: Latest 1.x stable

### AzureRM Provider
- Version: ~> 4.51.0
- Tested with: 4.51.0

### Migration Notes
See [TERRAFORM_MODULES_OPTIMIZATION_SUMMARY.md](./TERRAFORM_MODULES_OPTIMIZATION_SUMMARY.md) for:
- Breaking changes
- Migration steps
- Testing recommendations

## Additional Resources

- [Terraform Azure Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure Architecture Center](https://docs.microsoft.com/azure/architecture/)
- [Azure Security Best Practices](https://docs.microsoft.com/azure/security/fundamentals/best-practices-and-patterns)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)

---

**Last Updated:** November 18, 2025  
**Maintained By:** Infrastructure Team  
**Contact:** See repository README for support channels
