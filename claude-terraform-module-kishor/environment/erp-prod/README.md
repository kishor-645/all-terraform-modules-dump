# ERP Production Infrastructure

This directory contains the Terraform configuration for the ERP production environment based on the hub-spoke architecture design.

## Architecture Overview

### Hub Network (Hub VNet)
- Azure Firewall for centralized security
- Azure Bastion for secure VM access
- Jump Box for administration
- DNS resolution and routing

### Spoke Network (Spoke VNet)
- Private AKS cluster with Odoo workload
- Agent VM for management
- Private endpoints for all Azure services
- Internal Load Balancer

### Data Services
- PostgreSQL Flexible Server (private)
- Storage Account (private)
- Container Registry (private)
- Key Vault Premium (CMK enabled)

### Monitoring & Security
- Log Analytics Workspace
- Azure Policy
- Microsoft Defender
- Network Security Groups

### Connectivity
- VNet Peering (Hub-Spoke)
- Private DNS Zones
- Private Endpoints

## Prerequisites

1. **Azure Subscription** with appropriate permissions
2. **Terraform** >= 1.10.3
3. **Azure CLI** authenticated
4. **Service Principal** (optional, for automation)

## Quick Start

### 1. Configure Variables

Edit `terraform.tfvars`:
```hcl
# Project Configuration
project_name = "erp"
environment  = "prod"
location     = "eastus"

# Network Configuration
hub_vnet_address_space   = ["10.0.0.0/16"]
spoke_vnet_address_space = ["10.1.0.0/16"]

# Admin Credentials (use Azure Key Vault in production)
admin_username = "azureadmin"
# admin_password will be prompted or from Key Vault
```

### 2. Initialize Terraform

```bash
terraform init
```

### 3. Plan Deployment

```bash
terraform plan -out=tfplan
```

### 4. Apply Configuration

```bash
terraform apply tfplan
```

## Directory Structure

```
environment/erp-prod/
├── README.md                    # This file
├── main.tf                      # Main configuration entry point
├── provider.tf                  # Provider configuration
├── variables.tf                 # Variable definitions
├── terraform.tfvars            # Variable values (gitignored)
├── outputs.tf                   # Output values
│
├── 1-resource-groups.tf        # Resource groups
├── 2-networking.tf             # VNets, subnets, NSGs
├── 3-security.tf               # Key Vault, identities
├── 4-monitoring.tf             # Log Analytics, diagnostics
├── 5-hub-services.tf           # Firewall, Bastion, Jump Box
├── 6-data-services.tf          # PostgreSQL, Storage, ACR
├── 7-aks-cluster.tf            # AKS cluster configuration
├── 8-private-endpoints.tf      # Private endpoints
└── 9-dns-zones.tf              # Private DNS zones

```

## Deployment Order

Terraform will automatically handle dependencies, but the logical order is:

1. **Resource Groups** → Base organization
2. **Networking** → VNets, subnets, peering
3. **Security** → Key Vault, managed identities
4. **Monitoring** → Log Analytics
5. **Hub Services** → Firewall, Bastion, Jump Box
6. **Data Services** → PostgreSQL, Storage, ACR
7. **AKS Cluster** → Private AKS with node pools
8. **Private Endpoints** → Secure connectivity
9. **DNS Zones** → Name resolution

## Post-Deployment Steps

### 1. Connect to Jump Box via Bastion

```bash
# Get Bastion connection details
terraform output bastion_connection_info

# Connect via Azure Portal → Bastion
```

### 2. Configure AKS Access

```bash
# Get AKS credentials
az aks get-credentials \
  --resource-group rg-erp-prod-aks \
  --name aks-erp-prod \
  --admin

# Verify connectivity
kubectl get nodes
```

### 3. Deploy Odoo Application

```bash
# From Jump Box or with AKS private endpoint access
kubectl apply -f odoo-deployment.yaml
```

### 4. Configure Firewall Rules

```bash
# Add application-specific firewall rules
# See Azure Portal → Azure Firewall → Rules
```

## Security Features

✅ **Network Security**
- All resources in private subnets
- Azure Firewall for egress control
- NSGs on all subnets
- No public endpoints (except Firewall & Bastion)

✅ **Data Protection**
- Customer-Managed Keys (CMK) for encryption
- Private endpoints for all data services
- Disk encryption on VMs and AKS
- Geo-redundant backups

✅ **Access Control**
- Azure Bastion for secure VM access
- Private AKS cluster
- Azure AD authentication
- Role-based access control (RBAC)

✅ **Monitoring**
- Log Analytics for centralized logging
- NSG flow logs
- Azure Policy compliance
- Diagnostic settings on all resources

## Cost Estimation

Approximate monthly cost (East US, production):

| Resource | Cost/Month |
|----------|------------|
| Azure Firewall (Standard) | ~$1,250 |
| Azure Bastion (Standard) | ~$140 |
| AKS (3 D4s_v3 nodes) | ~$350 |
| PostgreSQL (GP_D4s_v3) | ~$280 |
| Storage Account (1TB) | ~$20 |
| Key Vault (Premium) | ~$5 |
| Container Registry (Premium) | ~$150 |
| Log Analytics (50GB) | ~$115 |
| **Total** | **~$2,310/month** |

*Costs vary by region and usage*

## Scaling Considerations

### AKS Node Pools
- Currently: 3 nodes (autoscaling enabled)
- Can scale: 3-10 nodes automatically
- Manual: Add user node pools as needed

### PostgreSQL
- Currently: GP_Standard_D4s_v3 (4 vCore)
- Scale up: Change SKU in variables
- High Availability: Enable in variables

### Storage
- Auto-grow enabled by default
- Monitor usage and adjust tier

## Troubleshooting

### Cannot access AKS
```bash
# Ensure you're connected via Jump Box or VPN
# Check private DNS resolution
nslookup aks-erp-prod-abc123.privatelink.eastus.azmk8s.io
```

### Firewall blocking traffic
```bash
# Check firewall logs in Log Analytics
# Add required rules to firewall policy
```

### Private endpoint not resolving
```bash
# Verify private DNS zone links
az network private-dns link vnet list \
  --resource-group rg-erp-prod-network \
  --zone-name privatelink.postgres.database.azure.com
```

## Maintenance

### Updating Resources

```bash
# Update Terraform configuration
terraform plan
terraform apply

# For AKS updates
az aks upgrade --name aks-erp-prod --kubernetes-version 1.28.3
```

### Backup Strategy

- **PostgreSQL**: Automated daily backups (30-day retention)
- **Storage Account**: Soft delete enabled (30 days)
- **AKS**: Application-level backups (Velero recommended)
- **Key Vault**: Soft delete + purge protection enabled

## Compliance & Governance

- **Azure Policy**: Applied at subscription/resource group level
- **CMK Encryption**: Enabled on PostgreSQL, Storage, AKS disks
- **Network Isolation**: All data services in private network
- **Audit Logs**: Sent to Log Analytics

## Support

For issues or questions:
1. Check Terraform outputs: `terraform output`
2. Review Azure Portal for resource status
3. Check Log Analytics for diagnostic logs
4. Contact infrastructure team

## Additional Resources

- [Module Documentation](../../MODULE_GUIDES_INDEX.md)
- [Optimization Summary](../../TERRAFORM_MODULES_OPTIMIZATION_SUMMARY.md)
- [Azure Architecture Center](https://docs.microsoft.com/azure/architecture/)

---

**Last Updated:** November 18, 2025
**Maintained By:** Infrastructure Team
