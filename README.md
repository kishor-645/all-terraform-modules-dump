# Azure ERP Infrastructure - Terraform Modules

This repository contains production-ready Terraform configurations for deploying enterprise ERP infrastructure on Microsoft Azure. It features simplified architecture with hub-spoke network topology, security-first design, and comprehensive monitoring.

## 📋 Projects Overview

### 1. **azure-terraform-modules2/** (Recommended)
The latest and most comprehensive version with complete documentation.

**Features:**
- Hub-Spoke network topology with Azure Firewall Premium
- Private AKS cluster with Istio service mesh
- PostgreSQL Flexible Server with private endpoints
- Azure DevOps CI/CD pipelines
- Comprehensive monitoring with Log Analytics

**Quick Start:**
```bash
cd azure-terraform-modules2/0-bootstrap
terraform init
terraform apply -var-file="bootstrap.tfvars"

cd ../environments/canada-central/prod
terraform init
terraform apply
```

### 2. **azure-terraform-modules/** (Simplified)
Simplified architecture focused on core infrastructure components.

**Features:**
- Single resource group per environment
- Centralized security with Azure Firewall
- Private AKS with Istio (inbuilt feature)
- Two-stage deployment process
- Lower cost footprint

### 3. **terraform-infrastructure-modules/**
Modular Terraform component library for custom deployments.

---

## 🏗️ What Gets Deployed

| Component | Details |
|-----------|---------|
| **Network** | Hub-Spoke topology with VNet peering, 2 VNets, 8+ subnets |
| **Compute** | Private AKS cluster with system & user node pools, jumpbox VM |
| **Data** | PostgreSQL Flexible Server, Storage Account, Container Registry |
| **Security** | Azure Firewall Premium, Bastion, NSGs, private endpoints |
| **Monitoring** | Log Analytics Workspace, Application Insights, Diagnostics |
| **Service Mesh** | Istio for microservices management |

---

## ✨ Key Features

- ✅ **Zero Trust Network** - All resources private with no public endpoints
- ✅ **Infrastructure as Code** - Fully automated with Terraform
- ✅ **Two-Stage Deployment** - Optimizes resource dependencies
- ✅ **Multi-Environment** - Dev and Production configurations
- ✅ **CI/CD Ready** - Azure DevOps pipeline integration
- ✅ **Comprehensive Security** - Firewall, private endpoints, encryption
- ✅ **Enterprise Logging** - Centralized monitoring for all resources
- ✅ **Auto-Scaling** - Node pools scale based on demand

---

## 📚 Documentation

Each project contains detailed documentation:

- **Quick Start Guides** - 30-minute deployment setup
- **Architecture Docs** - Network topology and design decisions
- **Deployment Guides** - Step-by-step instructions
- **Troubleshooting** - Common issues and solutions
- **Module References** - How to use and customize modules
- **Pipeline Setup** - CI/CD with Azure DevOps

---

## 🚀 Getting Started

### Prerequisites

- Terraform >= 1.0
- Azure CLI with active subscription
- kubectl (for AKS management)
- Appropriate Azure permissions (Owner/Contributor on subscription)

### Basic Deployment Flow

1. **Set up Azure storage for Terraform state** (Bootstrap)
   ```bash
   cd azure-terraform-modules2/0-bootstrap
   terraform apply
   ```

2. **Deploy infrastructure**
   ```bash
   cd ../environments/canada-central/prod
   terraform apply
   ```

3. **Configure AKS access**
   ```bash
   az aks get-credentials --resource-group <rg-name> --name <aks-name>
   ```

4. **Verify deployment**
   ```bash
   kubectl get nodes
   kubectl get svc -n istio-system
   ```

---

## 📂 Repository Structure

```
├── azure-terraform-modules/          # Simplified version
│   ├── 0-bootstrap/                  # State storage setup
│   ├── environments/                 # Dev & Prod configurations
│   ├── modules/                      # Reusable Terraform modules
│   ├── scripts/                      # Deployment scripts
│   └── docs/                         # Documentation
│
├── azure-terraform-modules2/         # Comprehensive version (recommended)
│   ├── 0-bootstrap/
│   ├── environments/
│   ├── modules/
│   ├── pipelines/                    # Azure DevOps pipeline configs
│   └── docs/
│
└── terraform-infrastructure-modules/ # Module library
    ├── modules/                      # Reusable components
    └── environments/                 # Environment-specific configs
```

---

## 📊 Resource Count & Cost

**Approximate resources deployed:** 45-50 Azure resources

**Estimated monthly cost:** $3,000 - $6,000 USD
(varies based on compute usage and data transfer)

---

## 🔧 Modules Included

The module libraries include:

- **Networking** - VNets, subnets, NSGs, firewalls, private endpoints
- **Compute** - AKS, VMs, scale sets
- **Storage** - Storage accounts, databases, registries
- **Security** - Key Vault, firewalls, policies
- **Monitoring** - Log Analytics, Application Insights
- **Data** - PostgreSQL, CosmosDB configurations

---

## 🔐 Security Considerations

- All resources deployed in private subnets
- Zero public IP addresses (except bastion)
- Azure Firewall for centralized traffic control
- Private endpoints for PaaS services
- Network Security Groups on all subnets
- Encryption at rest and in transit
- Azure Key Vault for secret management
- Log retention and audit trails

---

## 🛠️ Development

### Project Structure
- `modules/` - Reusable Terraform modules
- `environments/` - Environment-specific configurations
- `scripts/` - Deployment and utility scripts
- `pipelines/` - CI/CD configuration
- `docs/` - Documentation and guides

### Customization

Each module is self-contained and can be reused. Refer to the `MODULES-GUIDE.md` documentation in your chosen project for customization details.

---

## 📖 Common Tasks

**Deploy infrastructure:**
```bash
terraform plan
terraform apply
```

**Destroy infrastructure:**
```bash
terraform destroy
```

**Update module versions:**
Edit `versions.tf` or module references in configuration files

**Access AKS cluster:**
```bash
az aks get-credentials --resource-group <name> --name <name>
kubectl get nodes
```

**View logs:**
```bash
az monitor log-analytics query --workspace-id <id> --analytics-query "AzureDiagnostics | limit 100"
```

---

## ❓ Troubleshooting

**State lock issues:**
- Check Azure storage account
- Verify backend configuration in `backend.tf`

**Deployment failures:**
- Review Azure DevOps pipeline logs
- Check Azure subscription quotas
- Validate credentials and permissions

**Networking issues:**
- Verify NSG rules
- Check firewall rules
- Confirm private endpoint configurations

Refer to project-specific `TROUBLESHOOTING.md` for detailed solutions.

---

## 📝 License

This infrastructure code is provided as-is for educational and enterprise use.

---

## ⚠️ Important Security Notes

**Before deploying this infrastructure:**

1. **Example Passwords** - All example passwords (`ChangeMe123!@#`) must be changed
2. **Azure Key Vault** - Store all sensitive values in Azure Key Vault, not in code
3. **Environment Variables** - Use `.env.local` files (added to .gitignore) for local development
4. **Terraform State** - `.tfstate` files contain sensitive data - store in secured Azure Storage backend
5. **Access Control** - Implement proper Azure RBAC for infrastructure access
6. **Secrets Management** - Use Azure DevOps secrets or GitHub Secrets for CI/CD pipelines

**Default Credentials Table:**
| Resource | Default Username | Required Action |
|----------|-----------------|-----------------|
| VMs (Jumpbox/Agent) | `azureuser` | Change password before production |
| PostgreSQL | `azureadmin` | Set strong password via variables |
| All Resources | N/A | Use managed identities where possible |

---



For modifications or improvements:
1. Review the architecture documentation
2. Test changes in dev environment first
3. Update relevant documentation
4. Follow Terraform best practices

---

## 📧 Support

For detailed information:
- Check project-specific `README.md` files
- Review `docs/` folder for comprehensive guides
- Consult `TROUBLESHOOTING.md` for common issues

---

**Version:** 2.0 (November 2025)  
**Status:** Production Ready  
**Last Updated:** February 2026
