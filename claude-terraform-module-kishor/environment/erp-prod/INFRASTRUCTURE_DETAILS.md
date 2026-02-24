# ERP Production Infrastructure - Complete Technical Documentation

This document provides a comprehensive overview of the infrastructure that will be created when you apply the Terraform code in this directory.

---

## Table of Contents
1. [Overview](#overview)
2. [Resource Groups](#resource-groups)
3. [Network Architecture](#network-architecture)
4. [Security Infrastructure](#security-infrastructure)
5. [Hub Network Services](#hub-network-services)
6. [Data Services](#data-services)
7. [Kubernetes Platform](#kubernetes-platform)
8. [Private Connectivity](#private-connectivity)
9. [DNS Configuration](#dns-configuration)
10. [Monitoring & Logging](#monitoring--logging)
11. [Resource Connections](#resource-connections)
12. [IP Address Allocation](#ip-address-allocation)
13. [Data Flow](#data-flow)
14. [Security Features](#security-features)

---

## Overview

This infrastructure implements a **Hub-Spoke network architecture** for a production ERP system running on Azure Kubernetes Service (AKS) with Odoo as the workload.

### Total Resources Created
When you apply this Terraform code, approximately **60+ Azure resources** will be created across 7 resource groups.

### Architecture Pattern
- **Hub Network**: Centralized security and management (Firewall, Bastion, Jump Box)
- **Spoke Network**: Application workloads (AKS, databases, storage)
- **Private Networking**: All data services accessible only through private endpoints
- **Zero Trust**: No public access to data services

---

## Resource Groups

7 resource groups will be created to organize resources by function:

| Resource Group Name | Purpose | Resources |
|---------------------|---------|-----------|
| `rg-erp-prod-hub` | Hub Network | Hub VNet, Azure Firewall, Bastion, NSGs |
| `rg-erp-prod-spoke` | Spoke Network | Spoke VNet, Private Endpoints, NSGs, DNS Zones |
| `rg-erp-prod-aks` | Kubernetes | AKS Cluster, AKS Node Resource Group |
| `rg-erp-prod-data` | Data Services | PostgreSQL, Storage Account, Container Registry |
| `rg-erp-prod-security` | Security | Key Vault, Managed Identities, Encryption Keys |
| `rg-erp-prod-monitoring` | Monitoring | Log Analytics Workspace |
| `rg-erp-prod-compute` | Virtual Machines | Jump Box VM, Agent VM |

---

## Network Architecture

### Hub Virtual Network (10.0.0.0/16)

**Resource**: `vnet-erp-prod-hub`
**Address Space**: 10.0.0.0/16 (65,536 IP addresses)
**Location**: East US (configurable)

#### Hub Subnets

| Subnet Name | Address Prefix | Available IPs | Purpose |
|-------------|----------------|---------------|---------|
| **AzureFirewallSubnet** | 10.0.1.0/26 | 64 IPs | Azure Firewall (must be named exactly this) |
| **AzureBastionSubnet** | 10.0.2.0/27 | 32 IPs | Azure Bastion (must be named exactly this) |
| **snet-jumpbox** | 10.0.3.0/24 | 256 IPs | Jump Box VM for secure administration |

**Total Hub IPs**: 352 IPs allocated, ~65,000 IPs available for future expansion

---

### Spoke Virtual Network (10.1.0.0/16)

**Resource**: `vnet-erp-prod-spoke`
**Address Space**: 10.1.0.0/16 (65,536 IP addresses)
**Location**: East US (configurable)

#### Spoke Subnets

| Subnet Name | Address Prefix | Available IPs | Purpose |
|-------------|----------------|---------------|---------|
| **snet-aks** | 10.1.0.0/22 | 1,024 IPs | AKS cluster nodes and pods |
| **snet-agent-vm** | 10.1.4.0/24 | 256 IPs | Agent VM for AKS/DevOps management |
| **snet-private-endpoints** | 10.1.5.0/24 | 256 IPs | Private endpoints for Azure services |
| **snet-postgresql** | 10.1.6.0/24 | 256 IPs | PostgreSQL delegated subnet |

**Total Spoke IPs**: 1,792 IPs allocated, ~63,000 IPs available for future expansion

---

### VNet Peering

**Hub-to-Spoke Peering**: `peer-hub-to-spoke`
- Source: Hub VNet (10.0.0.0/16)
- Destination: Spoke VNet (10.1.0.0/16)
- Allow Forwarded Traffic: ✅ Yes
- Use Remote Gateways: ❌ No
- Allow Gateway Transit: ❌ No

**Spoke-to-Hub Peering**: `peer-spoke-to-hub`
- Source: Spoke VNet (10.1.0.0/16)
- Destination: Hub VNet (10.0.0.0/16)
- Allow Forwarded Traffic: ✅ Yes
- Use Remote Gateways: ❌ No
- Allow Gateway Transit: ❌ No

**Traffic Flow**: Resources in Hub and Spoke can communicate as if they were in the same network.

---

## Security Infrastructure

### Key Vault Premium

**Resource**: `kv-erp-prod-XXXXXX` (6 random characters for global uniqueness)
**SKU**: Premium (HSM-backed keys)
**Purpose**: Store secrets and Customer-Managed Keys (CMK) for encryption

**Features**:
- Azure RBAC authorization (modern approach)
- Soft delete enabled (90-day retention)
- Purge protection enabled
- Network access: Deny by default, allow only from specific subnets

**Allowed Networks**:
- 10.0.3.0/24 (Jump Box subnet)
- 10.1.0.0/22 (AKS subnet)
- 10.1.4.0/24 (Agent VM subnet)
- Azure Services (bypass for Azure platform)

---

### Managed Identities

4 User-Assigned Managed Identities for CMK encryption:

| Identity Name | Purpose | Key Vault Access |
|---------------|---------|------------------|
| `id-erp-prod-postgresql-cmk` | PostgreSQL encryption | Key Vault Crypto Service Encryption User |
| `id-erp-prod-storage-cmk` | Storage Account encryption | Key Vault Crypto Service Encryption User |
| `id-erp-prod-acr-cmk` | Container Registry encryption | Key Vault Crypto Service Encryption User |
| `id-erp-prod-disk-encryption` | VM/AKS disk encryption | Key Vault Crypto Service Encryption User |

---

### Encryption Keys

4 RSA 3072-bit keys in Key Vault (created only if `enable_cmk_encryption = true`):

| Key Name | Used For | Key Type | Key Size |
|----------|----------|----------|----------|
| `key-postgresql-cmk` | PostgreSQL database encryption | RSA | 3072 bits |
| `key-storage-cmk` | Storage Account encryption | RSA | 3072 bits |
| `key-acr-cmk` | Container Registry encryption | RSA | 3072 bits |
| `key-disk-encryption` | VM and AKS disk encryption | RSA | 3072 bits |

---

### Disk Encryption Set

**Resource**: `des-erp-prod`
**Purpose**: Encrypt OS and data disks for VMs and AKS nodes
**Key**: `key-disk-encryption` from Key Vault
**Identity**: `id-erp-prod-disk-encryption`

**Used By**:
- Jump Box VM OS disk
- Agent VM OS disk
- AKS node OS and data disks

---

## Hub Network Services

### Azure Firewall

**Resource**: `afw-erp-prod`
**SKU**: Standard (or Premium if specified)
**Subnet**: AzureFirewallSubnet (10.0.1.0/26)
**Public IP**: `pip-erp-prod-firewall` (Static, Standard SKU)
**Zones**: 1, 2, 3 (zone-redundant)

**Firewall Policy**: `afwp-erp-prod`
**Threat Intelligence Mode**: Alert (logs threats but doesn't block)

#### Network Rules

**Collection**: `allow-spoke-to-internet` (Priority 100)

| Rule Name | Protocol | Source | Destination | Ports | Purpose |
|-----------|----------|--------|-------------|-------|---------|
| allow-https | TCP | 10.1.0.0/16 | * | 443 | HTTPS traffic |
| allow-http | TCP | 10.1.0.0/16 | * | 80 | HTTP traffic |
| allow-dns | UDP | 10.1.0.0/16 | * | 53 | DNS queries |

#### Application Rules

**Collection**: `allow-azure-services` (Priority 100)

| Rule Name | Source | Protocol | Destination FQDNs |
|-----------|--------|----------|-------------------|
| allow-azure-management | 10.1.0.0/16 | HTTPS:443 | *.azure.com, *.microsoft.com, *.windows.net |

**Private IP Address**: Dynamically assigned from 10.0.1.0/26 subnet
**Public IP Address**: Static IP for outbound internet traffic

---

### Azure Bastion

**Resource**: `bas-erp-prod`
**SKU**: Standard
**Subnet**: AzureBastionSubnet (10.0.2.0/27)
**Public IP**: `pip-erp-prod-bastion` (Static, Standard SKU)

**Features**:
- ✅ Tunneling enabled (SSH/RDP tunneling)
- ✅ IP Connect enabled (connect via private IP)
- ✅ Copy/Paste enabled
- ✅ File copy enabled
- ❌ Shareable link disabled (security)

**Purpose**: Secure RDP/SSH access to VMs without exposing them to the internet

**How to Connect**: Azure Portal → Bastion → Connect to VM

---

### Jump Box Virtual Machine

**Resource**: `vm-erp-prod-jumpbox`
**Size**: Standard_B2ms (2 vCPUs, 8 GB RAM)
**OS**: Ubuntu Server 22.04 LTS (Jammy)
**Subnet**: snet-jumpbox (10.0.3.0/24)
**Private IP**: Dynamic (e.g., 10.0.3.4)
**Public IP**: ❌ None (access via Bastion only)

**Disk Configuration**:
- OS Disk: 128 GB Premium SSD
- Encryption: Customer-Managed Key (if CMK enabled)
- Caching: ReadWrite

**Security Features**:
- ✅ Secure Boot enabled
- ✅ vTPM (Virtual Trusted Platform Module) enabled
- ✅ Disk encryption with CMK
- ✅ Password authentication enabled (SSH also available)

**Admin Credentials**:
- Username: `azureadmin` (configurable)
- Password: From `terraform.tfvars` (⚠️ store securely!)

**Purpose**: Secure administration gateway to access spoke network resources

---

## Data Services

### PostgreSQL Flexible Server

**Resource**: `psql-erp-prod`
**Version**: PostgreSQL 15
**SKU**: GP_Standard_D4s_v3 (General Purpose, 4 vCores)
**Storage**: 128 GB (131,072 MB)
**Subnet**: snet-postgresql (10.1.6.0/24) - Delegated subnet

**Network Configuration**:
- Private DNS Zone: `privatelink.postgres.database.azure.com`
- Public Access: ❌ Disabled
- Access Method: Private endpoint only via delegated subnet

**High Availability**:
- Mode: ZoneRedundant
- Standby Zone: Zone 2
- Automatic failover: ✅ Enabled

**Backup Configuration**:
- Retention: 30 days
- Geo-Redundant: ✅ Enabled (backups replicated to paired region)
- Point-in-Time Restore: ✅ Available

**Encryption**:
- Data at Rest: Customer-Managed Key (if CMK enabled)
- Data in Transit: TLS 1.2 enforced
- CMK Identity: `id-erp-prod-postgresql-cmk`
- CMK Key: `key-postgresql-cmk`

**Admin Credentials**:
- Username: `azureadmin` (configurable)
- Password: From `terraform.tfvars`

**Connection String** (from spoke network):
```
postgresql://azureadmin@psql-erp-prod:PASSWORD@psql-erp-prod.postgres.database.azure.com/postgres?sslmode=require
```

**Private FQDN**: `psql-erp-prod.postgres.database.azure.com` → Resolves to private IP in 10.1.6.0/24

---

### Storage Account

**Resource**: `sterprodXXXXXX` (6 random characters, globally unique)
**SKU**: Standard GRS (Geo-Redundant Storage)
**Kind**: StorageV2 (general-purpose v2)
**Subnet**: Access via private endpoint in snet-private-endpoints

**Security Configuration**:
- Public Access: ❌ Disabled
- HTTPS Only: ✅ Required
- Minimum TLS: 1.2
- Shared Access Key: ✅ Enabled
- Allow Blob Public Access: ❌ Disabled

**Blob Properties**:
- Versioning: ✅ Enabled
- Change Feed: ✅ Enabled
- Soft Delete: ✅ 30 days (blobs)
- Container Soft Delete: ✅ 30 days
- Last Access Time Tracking: ✅ Enabled

**Encryption**:
- Infrastructure Encryption: ✅ Enabled
- Customer-Managed Key: ✅ Enabled (if CMK enabled)
- CMK Identity: `id-erp-prod-storage-cmk`
- CMK Key: `key-storage-cmk`

**Access Method**:
- Private endpoints for blob and file services
- Private DNS zones for name resolution

**Endpoints**:
- Blob: `https://sterprodXXXXXX.blob.core.windows.net` → Private IP
- File: `https://sterprodXXXXXX.file.core.windows.net` → Private IP
- Queue: `https://sterprodXXXXXX.queue.core.windows.net`
- Table: `https://sterprodXXXXXX.table.core.windows.net`

---

### Azure Container Registry (ACR)

**Resource**: `acrerprodXXXXXX` (6 random characters, globally unique)
**SKU**: Premium (required for CMK and zone redundancy)
**Subnet**: Access via private endpoint in snet-private-endpoints

**Features**:
- Zone Redundancy: ✅ Enabled (replicated across 3 zones)
- Public Access: ❌ Disabled
- Admin User: ❌ Disabled (use managed identities)
- Quarantine Policy: ✅ Enabled (scan images before use)
- Trust Policy: ✅ Enabled (content trust)
- Retention Policy: ✅ 30 days for untagged manifests

**Encryption**:
- Customer-Managed Key: ✅ Enabled (if CMK enabled and Premium SKU)
- CMK Identity: `id-erp-prod-acr-cmk`
- CMK Key: `key-acr-cmk`

**Access Method**: Private endpoint only

**Login Server**: `acrerprodXXXXXX.azurecr.io` → Resolves to private IP

**AKS Integration**: AKS cluster identity automatically gets AcrPull role assignment

**Usage**:
```bash
# Login (from allowed networks)
az acr login --name acrerprodXXXXXX

# Pull image in AKS
kubectl run app --image=acrerprodXXXXXX.azurecr.io/myapp:v1
```

---

## Kubernetes Platform

### AKS Private Cluster

**Resource**: `aks-erp-prod`
**Kubernetes Version**: 1.28.3
**DNS Prefix**: `erp-prod`
**SKU Tier**: Standard (99.9% SLA with uptime guarantee)
**Subnet**: snet-aks (10.1.0.0/22)

**Cluster Type**: Private Cluster
- API Server: ❌ Not publicly accessible
- Access Method: Only from connected VNets (Hub/Spoke)
- Private FQDN: `aks-erp-prod-XXXXX.privatelink.eastus.azmk8s.io`

**Identity**: SystemAssigned Managed Identity

---

#### Default Node Pool (System Pool)

**Name**: `system`
**Purpose**: Run system pods (CoreDNS, metrics-server, etc.)

**Configuration**:
- VM Size: Standard_D4s_v3 (4 vCPUs, 16 GB RAM)
- Initial Node Count: 3 nodes
- Availability Zones: 1, 2, 3 (zone-redundant)

**Auto-scaling**:
- Enabled: ✅ Yes
- Minimum Nodes: 3
- Maximum Nodes: 10
- Scaling Trigger: CPU/Memory utilization

**Network Configuration**:
- Subnet: 10.1.0.0/22 (1,024 IPs available)
- IP Allocation: ~30 IPs per node (includes pods)
- Maximum Nodes Supported: ~30 nodes in this subnet

---

#### Network Configuration

**Network Plugin**: Azure CNI
- Each pod gets an IP from the VNet subnet
- Direct pod-to-pod communication
- No NAT between pods and other VNet resources

**Network Policy**: Calico
- Kubernetes network policies supported
- Fine-grained pod-to-pod traffic control

**Service Configuration**:
- Service CIDR: 10.2.0.0/16 (separate from VNet)
- DNS Service IP: 10.2.0.10
- Load Balancer SKU: Standard
- Outbound Type: loadBalancer

---

#### AKS Networking Details

**Pod IP Allocation**:
- Pods get IPs from: 10.1.0.0/22
- Example Pod IP: 10.1.2.45
- Services get IPs from: 10.2.0.0/16
- Example Service IP: 10.2.15.20

**DNS**:
- CoreDNS Service IP: 10.2.0.10
- External DNS: Azure-provided DNS (168.63.129.16)

**Load Balancer**:
- Type: Internal Load Balancer (no public IP)
- Frontend IP: Assigned from snet-aks subnet
- Backend Pool: AKS nodes

---

#### AKS Security Features

**Disk Encryption**:
- OS Disks: Encrypted with CMK (if enabled)
- Data Disks: Encrypted with CMK (if enabled)
- Encryption Set: `des-erp-prod`

**RBAC**: ✅ Enabled (Kubernetes RBAC)

**Integration**:
- Container Registry: Connected to `acrerprodXXXXXX`
- Key Vault: Connected to `kv-erp-prod-XXXXXX` (for secrets)

---

#### Maintenance Window

**Schedule**: Weekly maintenance window
- Day: Sunday
- Start Time: 02:00 (2 AM)
- UTC Offset: -05:00 (Eastern Time)
- Duration: 4 hours
- Frequency: Weekly (Interval: 1)
- Start Date: 2025-01-01

**Purpose**: Automatic security patches and updates during scheduled window

---

#### Node Resource Group

**Name**: `MC_rg-erp-prod-aks_aks-erp-prod_eastus` (auto-created by Azure)

**Contains**:
- Virtual Machine Scale Sets (VMSS) for node pools
- Network interfaces for nodes
- Managed disks for nodes
- Internal load balancer
- Network security groups
- Route tables

⚠️ **Warning**: Do not manually modify resources in this group

---

### Agent Virtual Machine

**Resource**: `vm-erp-prod-agent`
**Size**: Standard_D2s_v3 (2 vCPUs, 8 GB RAM)
**OS**: Ubuntu Server 22.04 LTS (Jammy)
**Subnet**: snet-agent-vm (10.1.4.0/24)
**Private IP**: Dynamic (e.g., 10.1.4.4)
**Public IP**: ❌ None

**Purpose**:
- AKS management (kubectl, helm)
- CI/CD agent (Azure DevOps, GitHub Actions)
- Container image builds
- Database migrations

**Disk Configuration**:
- OS Disk: 128 GB Premium SSD
- Encryption: Customer-Managed Key (if CMK enabled)

**Security Features**:
- ✅ Secure Boot enabled
- ✅ vTPM enabled
- ✅ Disk encryption with CMK

**Access**: Via Jump Box (SSH from 10.0.3.0/24)

**Pre-installed Tools** (you need to install):
- kubectl (for AKS management)
- Azure CLI
- Docker
- Helm
- Git

---

## Private Connectivity

### Private Endpoints

4 private endpoints created in `snet-private-endpoints` (10.1.5.0/24):

| Private Endpoint | Target Resource | Subresource | Private IP Example |
|------------------|-----------------|-------------|-------------------|
| `pe-erp-prod-storage-blob` | Storage Account | blob | 10.1.5.4 |
| `pe-erp-prod-storage-file` | Storage Account | file | 10.1.5.5 |
| `pe-erp-prod-acr` | Container Registry | registry | 10.1.5.6 |
| `pe-erp-prod-keyvault` | Key Vault | vault | 10.1.5.7 |

**How Private Endpoints Work**:
1. Each private endpoint gets a network interface in the subnet
2. Network interface gets a private IP from 10.1.5.0/24
3. DNS zones map public FQDNs to private IPs
4. Traffic stays within Azure backbone (never leaves VNet)

**Example Flow** (Accessing Storage):
```
AKS Pod → DNS Query: sterprodXXXXXX.blob.core.windows.net
↓
Private DNS Zone → Returns: 10.1.5.4
↓
Pod connects to 10.1.5.4 (private endpoint)
↓
Private Endpoint → Storage Account (private connection)
```

---

## DNS Configuration

### Private DNS Zones

5 private DNS zones for name resolution:

| DNS Zone | Purpose | Example FQDN | Resolves To |
|----------|---------|--------------|-------------|
| `privatelink.postgres.database.azure.com` | PostgreSQL | psql-erp-prod.postgres.database.azure.com | 10.1.6.X |
| `privatelink.blob.core.windows.net` | Storage Blob | sterprodXXXXXX.blob.core.windows.net | 10.1.5.4 |
| `privatelink.file.core.windows.net` | Storage File | sterprodXXXXXX.file.core.windows.net | 10.1.5.5 |
| `privatelink.azurecr.io` | Container Registry | acrerprodXXXXXX.azurecr.io | 10.1.5.6 |
| `privatelink.vaultcore.azure.net` | Key Vault | kv-erp-prod-XXXXXX.vault.azure.net | 10.1.5.7 |

---

### VNet Links (DNS Resolution)

Each DNS zone is linked to **both Hub and Spoke VNets**:

**For each DNS zone**:
- Link to Spoke VNet: `pdnslink-{service}-spoke`
- Link to Hub VNet: `pdnslink-{service}-hub`
- Registration Enabled: ❌ No (static DNS records from private endpoints)

**Why Both VNets?**
- Resources in Hub (Jump Box) can resolve private service names
- Resources in Spoke (AKS, Agent VM) can resolve private service names

**DNS Query Flow**:
```
VM/Pod → Azure DNS (168.63.129.16)
↓
Azure DNS checks VNet-linked Private DNS Zones
↓
Finds matching zone → Returns private IP
↓
VM/Pod connects to private IP
```

---

## Monitoring & Logging

### Log Analytics Workspace

**Resource**: `log-erp-prod`
**SKU**: PerGB2018 (Pay-as-you-go)
**Retention**: 90 days
**Location**: East US

**Purpose**: Centralized logging for all resources

**Logs Collected** (via Diagnostic Settings):
- Azure Firewall logs (network traffic, threats)
- NSG flow logs
- AKS cluster logs (control plane, audit)
- PostgreSQL logs (queries, connections)
- Storage account logs (blob operations)
- Key Vault access logs
- Bastion connection logs

**Query Interface**: Log Analytics in Azure Portal

**Example Queries**:
```kusto
// Firewall denied connections
AzureDiagnostics
| where Category == "AzureFirewallNetworkRule"
| where msg_s contains "Deny"

// AKS pod failures
ContainerLog
| where LogEntry contains "error"

// Key Vault access
AzureDiagnostics
| where ResourceType == "VAULTS"
| where OperationName == "VaultGet"
```

---

## Resource Connections

### Connection Map

```
┌─────────────────────────────────────────────────────────────────────┐
│                          INTERNET                                    │
└────────────┬────────────────────────────────────────────┬───────────┘
             │                                             │
    ┌────────▼─────────┐                         ┌────────▼─────────┐
    │  Firewall Public │                         │ Bastion Public   │
    │  IP (Static)     │                         │ IP (Static)      │
    └────────┬─────────┘                         └────────┬─────────┘
             │                                             │
┌────────────┴──────────────────────────────────────────────┴──────────┐
│                       HUB VNET (10.0.0.0/16)                         │
│  ┌─────────────────┐  ┌──────────────┐  ┌────────────────────────┐  │
│  │ Azure Firewall  │  │ Azure Bastion│  │ Jump Box VM            │  │
│  │ 10.0.1.0/26     │  │ 10.0.2.0/27  │  │ 10.0.3.0/24            │  │
│  │ (Outbound)      │  │ (RDP/SSH)    │  │ Private: 10.0.3.4      │  │
│  └─────────────────┘  └──────────────┘  └────────┬───────────────┘  │
└──────────────────────────────────────────────────┼───────────────────┘
                                                    │
                            VNet Peering (Allow Forwarded Traffic)
                                                    │
┌───────────────────────────────────────────────────┼───────────────────┐
│                    SPOKE VNET (10.1.0.0/16)       │                   │
│  ┌────────────────────────────────────────────────┼─────────────────┐ │
│  │                    AKS Subnet (10.1.0.0/22)    ▼                 │ │
│  │  ┌─────────────────────────────────────────────────────────┐    │ │
│  │  │ AKS Private Cluster (aks-erp-prod)                      │    │ │
│  │  │ ┌──────────┐ ┌──────────┐ ┌──────────┐                 │    │ │
│  │  │ │ Node 1   │ │ Node 2   │ │ Node 3   │ (System Pool)   │    │ │
│  │  │ │ Zone 1   │ │ Zone 2   │ │ Zone 3   │                 │    │ │
│  │  │ └────┬─────┘ └────┬─────┘ └────┬─────┘                 │    │ │
│  │  │      │            │            │                        │    │ │
│  │  │      └────────────┴────────────┴──► Load Balancer      │    │ │
│  │  │                                    (Internal)           │    │ │
│  │  └────────────────────────────┬────────────────────────────┘    │ │
│  └───────────────────────────────┼─────────────────────────────────┘ │
│                                  │                                   │
│  ┌───────────────────────────────▼─────────────────────────────────┐ │
│  │           Private Endpoints Subnet (10.1.5.0/24)                │ │
│  │  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────────┐   │ │
│  │  │ Storage  │ │ Storage  │ │   ACR    │ │   Key Vault      │   │ │
│  │  │ Blob PE  │ │ File PE  │ │    PE    │ │      PE          │   │ │
│  │  │ 10.1.5.4 │ │ 10.1.5.5 │ │ 10.1.5.6 │ │    10.1.5.7      │   │ │
│  │  └────┬─────┘ └────┬─────┘ └────┬─────┘ └────┬─────────────┘   │ │
│  └───────┼────────────┼────────────┼─────────────┼─────────────────┘ │
│          │            │            │             │                   │
│          ▼            ▼            ▼             ▼                   │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                    DATA SERVICES                              │   │
│  │  ┌────────────┐ ┌────────────┐ ┌──────────┐ ┌─────────────┐  │   │
│  │  │ Storage    │ │ Storage    │ │   ACR    │ │ Key Vault   │  │   │
│  │  │ Account    │ │ Account    │ │ Premium  │ │  Premium    │  │   │
│  │  │ (Blob)     │ │ (File)     │ │ Registry │ │             │  │   │
│  │  └────────────┘ └────────────┘ └──────────┘ └─────────────┘  │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │      PostgreSQL Delegated Subnet (10.1.6.0/24)               │   │
│  │  ┌────────────────────────────────────────────────────────┐  │   │
│  │  │ PostgreSQL Flexible Server (psql-erp-prod)             │  │   │
│  │  │ - Primary: Zone 1                                      │  │   │
│  │  │ - Standby: Zone 2 (HA enabled)                         │  │   │
│  │  └────────────────────────────────────────────────────────┘  │   │
│  └──────────────────────────────────────────────────────────────┘   │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │           Agent VM Subnet (10.1.4.0/24)                      │   │
│  │  ┌────────────────────────────────────────────────────────┐  │   │
│  │  │ Agent VM (vm-erp-prod-agent)                           │  │   │
│  │  │ Private IP: 10.1.4.4                                   │  │   │
│  │  │ Purpose: AKS/DevOps management                         │  │   │
│  │  └────────────────────────────────────────────────────────┘  │   │
│  └──────────────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────────┐
│                   CROSS-RESOURCE SERVICES                            │
│  ┌────────────────┐  ┌──────────────────┐  ┌────────────────────┐   │
│  │ Log Analytics  │  │ Managed          │  │ Private DNS        │   │
│  │ Workspace      │  │ Identities (4)   │  │ Zones (5)          │   │
│  │ (Monitoring)   │  │ (Security)       │  │ (Name Resolution)  │   │
│  └────────────────┘  └──────────────────┘  └────────────────────┘   │
└──────────────────────────────────────────────────────────────────────┘
```

---

## IP Address Allocation

### Complete IP Address Plan

| Network Component | IP Range | First Usable | Last Usable | Total IPs | Allocated |
|-------------------|----------|--------------|-------------|-----------|-----------|
| **HUB VNET** | 10.0.0.0/16 | 10.0.0.1 | 10.0.255.254 | 65,536 | ~350 |
| AzureFirewallSubnet | 10.0.1.0/26 | 10.0.1.4 | 10.0.1.62 | 64 | ~10 |
| AzureBastionSubnet | 10.0.2.0/27 | 10.0.2.4 | 10.0.2.30 | 32 | ~5 |
| snet-jumpbox | 10.0.3.0/24 | 10.0.3.4 | 10.0.3.254 | 256 | ~1 |
| **SPOKE VNET** | 10.1.0.0/16 | 10.1.0.1 | 10.1.255.254 | 65,536 | ~1,800 |
| snet-aks | 10.1.0.0/22 | 10.1.0.4 | 10.1.3.254 | 1,024 | ~100 |
| snet-agent-vm | 10.1.4.0/24 | 10.1.4.4 | 10.1.4.254 | 256 | ~1 |
| snet-private-endpoints | 10.1.5.0/24 | 10.1.5.4 | 10.1.5.254 | 256 | ~4 |
| snet-postgresql | 10.1.6.0/24 | 10.1.6.4 | 10.1.6.254 | 256 | ~2 |
| **AKS SERVICES** | 10.2.0.0/16 | 10.2.0.1 | 10.2.255.254 | 65,536 | ~50 |
| Kubernetes Services | 10.2.0.0/16 | - | - | 65,536 | Dynamic |

**Notes**:
- Azure reserves first 3 IPs (.0, .1, .2, .3) and last IP (.255) in each subnet
- AKS allocates ~30 IPs per node (for pods)
- Service CIDR (10.2.0.0/16) is virtual, not part of VNet

---

### Example IP Assignments (After Deployment)

| Resource | IP Address | Subnet |
|----------|------------|--------|
| Azure Firewall | 10.0.1.4 | AzureFirewallSubnet |
| Azure Bastion | 10.0.2.4 | AzureBastionSubnet |
| Jump Box VM | 10.0.3.4 | snet-jumpbox |
| AKS Node 1 | 10.1.0.4 | snet-aks |
| AKS Node 2 | 10.1.0.5 | snet-aks |
| AKS Node 3 | 10.1.0.6 | snet-aks |
| AKS Load Balancer | 10.1.0.10 | snet-aks |
| Example Pod 1 | 10.1.0.50 | snet-aks |
| Example Pod 2 | 10.1.0.51 | snet-aks |
| Agent VM | 10.1.4.4 | snet-agent-vm |
| Storage Blob PE | 10.1.5.4 | snet-private-endpoints |
| Storage File PE | 10.1.5.5 | snet-private-endpoints |
| ACR PE | 10.1.5.6 | snet-private-endpoints |
| Key Vault PE | 10.1.5.7 | snet-private-endpoints |
| PostgreSQL Primary | 10.1.6.4 | snet-postgresql |
| PostgreSQL Standby | 10.1.6.5 | snet-postgresql |
| CoreDNS Service | 10.2.0.10 | AKS Services (virtual) |
| Kubernetes API | 10.2.0.1 | AKS Services (virtual) |

---

## Data Flow

### Flow 1: User Accessing Jump Box

```
User
  ↓
Azure Portal (portal.azure.com)
  ↓
Azure Bastion (bas-erp-prod)
  ↓ RDP/SSH over HTTPS (port 443)
Jump Box VM (10.0.3.4)
  ↓ Can now SSH to Agent VM or access AKS
Agent VM (10.1.4.4) or AKS API
```

**Security**: No public IP on Jump Box, no inbound internet access

---

### Flow 2: Application Running on AKS Accessing Database

```
Pod in AKS (e.g., 10.1.0.50)
  ↓
DNS Query: psql-erp-prod.postgres.database.azure.com
  ↓
Private DNS Zone: privatelink.postgres.database.azure.com
  ↓ Returns private IP
PostgreSQL in delegated subnet (10.1.6.4)
  ↓ TLS 1.2 encrypted connection
Database connection established
```

**Security**: Traffic never leaves Azure VNet, encrypted in transit

---

### Flow 3: AKS Pulling Container Image from ACR

```
Kubelet on AKS Node (10.1.0.4)
  ↓
DNS Query: acrerprodXXXXXX.azurecr.io
  ↓
Private DNS Zone: privatelink.azurecr.io
  ↓ Returns private IP
ACR Private Endpoint (10.1.5.6)
  ↓
Azure Container Registry
  ↓ Image pulled over private connection
Container started on node
```

**Security**: AKS managed identity authenticated to ACR, no credentials needed

---

### Flow 4: Application Storing File to Storage Account

```
Pod in AKS (10.1.0.50)
  ↓
DNS Query: sterprodXXXXXX.blob.core.windows.net
  ↓
Private DNS Zone: privatelink.blob.core.windows.net
  ↓ Returns private IP
Storage Blob Private Endpoint (10.1.5.4)
  ↓
Storage Account (Blob Service)
  ↓ File uploaded (HTTPS/TLS 1.2)
File stored with CMK encryption
```

**Security**: Private endpoint, CMK encryption at rest, TLS in transit

---

### Flow 5: Outbound Internet Access from AKS

```
Pod in AKS (10.1.0.50)
  ↓ Needs to access internet (e.g., apt-get update)
AKS Load Balancer (10.1.0.10)
  ↓ Forwarded traffic allowed via VNet peering
Azure Firewall (10.0.1.4)
  ↓ Firewall rules evaluated
  ↓ If allowed (HTTP/HTTPS/DNS)
Firewall Public IP
  ↓
Internet
```

**Security**: Centralized egress control, all traffic logged

---

### Flow 6: Accessing Key Vault Secret from AKS

```
Pod in AKS (10.1.0.50)
  ↓ Using CSI Secret Store driver
DNS Query: kv-erp-prod-XXXXXX.vault.azure.net
  ↓
Private DNS Zone: privatelink.vaultcore.azure.net
  ↓ Returns private IP
Key Vault Private Endpoint (10.1.5.7)
  ↓
Key Vault (kv-erp-prod-XXXXXX)
  ↓ AKS managed identity authenticated
  ↓ RBAC authorization checked
Secret retrieved and mounted to pod
```

**Security**: Managed identity, RBAC, private endpoint, audit logged

---

## Security Features

### Network Security Groups (NSGs)

#### NSG: nsg-jumpbox (Applied to snet-jumpbox)

| Rule Name | Priority | Direction | Access | Protocol | Source | Dest | Ports |
|-----------|----------|-----------|--------|----------|--------|------|-------|
| Allow-SSH-From-Bastion | 100 | Inbound | Allow | TCP | 10.0.2.0/27 | * | 22 |
| Allow-RDP-From-Bastion | 110 | Inbound | Allow | TCP | 10.0.2.0/27 | * | 3389 |
| Deny-All-Inbound | 4096 | Inbound | Deny | * | * | * | * |

**Purpose**: Only allow SSH/RDP from Bastion subnet, deny all other inbound

---

#### NSG: nsg-aks (Applied to snet-aks)

| Rule Name | Priority | Direction | Access | Protocol | Source | Dest | Ports |
|-----------|----------|-----------|--------|----------|--------|------|-------|
| Allow-LoadBalancer | 100 | Inbound | Allow | * | AzureLoadBalancer | * | * |
| Allow-AKS-Internal | 110 | Inbound | Allow | * | 10.1.0.0/22 | * | * |

**Purpose**: Allow Azure Load Balancer and internal AKS traffic

---

#### NSG: nsg-agent-vm (Applied to snet-agent-vm)

| Rule Name | Priority | Direction | Access | Protocol | Source | Dest | Ports |
|-----------|----------|-----------|--------|----------|--------|------|-------|
| Allow-SSH-From-JumpBox | 100 | Inbound | Allow | TCP | 10.0.3.0/24 | * | 22 |

**Purpose**: Only allow SSH from Jump Box subnet

---

#### NSG: nsg-private-endpoints (Applied to snet-private-endpoints)

| Rule Name | Priority | Direction | Access | Protocol | Source | Dest | Ports |
|-----------|----------|-----------|--------|----------|--------|------|-------|
| Allow-Spoke-VNet | 100 | Inbound | Allow | * | VirtualNetwork | * | * |

**Purpose**: Allow all traffic from VNet to private endpoints

---

### Encryption Summary

| Resource | Encryption at Rest | Encryption in Transit | Key Type |
|----------|-------------------|----------------------|----------|
| PostgreSQL | ✅ CMK (optional) | ✅ TLS 1.2 required | RSA 3072 |
| Storage Account | ✅ CMK (optional) | ✅ HTTPS required, TLS 1.2 | RSA 3072 |
| Container Registry | ✅ CMK (optional, Premium) | ✅ HTTPS required | RSA 3072 |
| Key Vault | ✅ HSM-backed (Premium) | ✅ TLS 1.2 | - |
| VM OS Disks | ✅ CMK via Disk Encryption Set | ✅ N/A | RSA 3072 |
| AKS Node Disks | ✅ CMK via Disk Encryption Set | ✅ N/A | RSA 3072 |

**CMK Management**: All encryption keys stored in Azure Key Vault Premium (HSM-backed)

---

### Identity and Access Management

**Service Principals**: ❌ Not used (deprecated)
**Managed Identities**: ✅ Used for all Azure service authentication

**Identities in Use**:

1. **AKS Cluster Identity** (System-Assigned)
   - Access to: Virtual Networks, Load Balancers, Managed Disks
   - Role: Contributor on node resource group

2. **AKS Kubelet Identity** (System-Assigned)
   - Access to: Container Registry (AcrPull role)
   - Purpose: Pull container images

3. **User-Assigned Identities** (4 identities for CMK):
   - PostgreSQL CMK Identity → Key Vault Crypto Service Encryption User
   - Storage CMK Identity → Key Vault Crypto Service Encryption User
   - ACR CMK Identity → Key Vault Crypto Service Encryption User
   - Disk Encryption Identity → Key Vault Crypto Service Encryption User

4. **Current User/Service Principal** (from terraform execution):
   - Key Vault Administrator role (to create keys)

**No Passwords** used for service-to-service authentication!

---

### Compliance Features

✅ **Network Isolation**: All data services in private network
✅ **Encryption at Rest**: CMK available for all supported resources
✅ **Encryption in Transit**: TLS 1.2+ enforced everywhere
✅ **Audit Logging**: All operations logged to Log Analytics
✅ **Soft Delete**: Key Vault (90 days), Storage (30 days)
✅ **Purge Protection**: Key Vault cannot be permanently deleted
✅ **Geo-Redundancy**: PostgreSQL backups, Storage (GRS)
✅ **High Availability**: AKS (multi-zone), PostgreSQL (zone-redundant)
✅ **No Public Access**: Data services not accessible from internet
✅ **Least Privilege**: RBAC enforced, managed identities only

---

## Deployment Timeline

When you run `terraform apply`, resources are created in this order (approximate times):

| Step | Resources | Estimated Time | Dependencies |
|------|-----------|----------------|--------------|
| 1 | Resource Groups (7) | 30 seconds | None |
| 2 | VNets, Subnets | 2 minutes | Resource Groups |
| 3 | NSGs, NSG Associations | 1 minute | Subnets |
| 4 | VNet Peering | 1 minute | VNets |
| 5 | Key Vault, Identities | 2 minutes | Resource Groups, VNets |
| 6 | Key Vault Keys | 1 minute | Key Vault, RBAC roles |
| 7 | Disk Encryption Set | 2 minutes | Keys, Identities |
| 8 | Log Analytics | 2 minutes | Resource Groups |
| 9 | Public IPs (Firewall, Bastion) | 1 minute | Resource Groups |
| 10 | Azure Firewall | 10 minutes | Public IP, Hub VNet |
| 11 | Azure Bastion | 10 minutes | Public IP, Hub VNet |
| 12 | Storage Account | 3 minutes | Resource Groups |
| 13 | Container Registry | 5 minutes | Resource Groups |
| 14 | Private DNS Zones | 2 minutes | Resource Groups |
| 15 | Private Endpoints | 5 minutes | Services, Subnets, DNS Zones |
| 16 | PostgreSQL Flexible Server | 15 minutes | Delegated Subnet, DNS Zone |
| 17 | Jump Box VM | 5 minutes | Subnet, Disk Encryption Set |
| 18 | Agent VM | 5 minutes | Subnet, Disk Encryption Set |
| 19 | AKS Cluster | 15-20 minutes | Subnet, ACR, Key Vault |

**Total Deployment Time**: Approximately **60-75 minutes**

**Note**: Times are estimates and may vary based on Azure region and current load.

---

## Cost Breakdown (Monthly Estimate)

Based on **East US** region, **24/7 uptime**, **production configuration**:

| Resource | SKU/Size | Quantity | Cost/Month (USD) |
|----------|----------|----------|------------------|
| **Networking** | | | **$1,390** |
| Azure Firewall | Standard | 1 | $950 |
| Azure Bastion | Standard | 1 | $140 |
| Public IPs (Standard) | Static | 2 | $8 |
| VNet Peering | Data transfer | Variable | ~$10 |
| Private Endpoints | 4 endpoints | 4 | $16 ($4 each) |
| NSGs | Free | 4 | $0 |
| Private DNS Zones | 5 zones | 5 | $2.50 |
| **Compute** | | | **$440** |
| AKS Cluster (Control Plane) | Standard tier | 1 | $73 |
| AKS Nodes (D4s_v3) | 3 nodes | 3 | $280 ($93 each) |
| Jump Box VM (B2ms) | 2 vCPU, 8 GB | 1 | $60 |
| Agent VM (D2s_v3) | 2 vCPU, 8 GB | 1 | $70 |
| **Data Services** | | | **$450** |
| PostgreSQL (GP_D4s_v3) | 4 vCore, 128 GB, HA | 1 | $280 |
| Storage Account (GRS) | 1 TB, GRS | 1 | $45 |
| Container Registry | Premium | 1 | $150 |
| **Security** | | | **$5** |
| Key Vault | Premium | 1 | $5 (base) |
| Key Vault Operations | 10K ops | Variable | ~$5 |
| Managed Identities | Free | 4 | $0 |
| Disk Encryption Sets | Free | 1 | $0 |
| **Monitoring** | | | **$115** |
| Log Analytics | 50 GB/month | 1 | $115 |
| **Managed Disks** | | | **$60** |
| Premium SSD (P10) | 128 GB | 3 | $38 |
| AKS Node Disks | Included | - | $0 |
| | | **TOTAL** | **~$2,460/month** |

**Cost Optimization Tips**:
- **Dev/Test**: Use Standard tier instead of Premium, reduce node count
- **Non-CMK**: Disable CMK to reduce Key Vault operations cost
- **Firewall**: Use Standard tier or consider NAT Gateway alternative
- **Storage**: Use LRS instead of GRS for non-production
- **AKS**: Use smaller VM sizes (D2s_v3 instead of D4s_v3)

---

## Post-Deployment Checklist

After `terraform apply` completes successfully:

### 1. Verify Connectivity

```bash
# Get AKS credentials
az aks get-credentials \
  --resource-group rg-erp-prod-aks \
  --name aks-erp-prod \
  --admin

# Verify nodes
kubectl get nodes

# Expected output: 3 nodes in Ready state
```

### 2. Connect to Jump Box

1. Go to Azure Portal
2. Navigate to `vm-erp-prod-jumpbox`
3. Click "Connect" → "Bastion"
4. Enter credentials from `terraform.tfvars`
5. You should now have SSH/RDP access

### 3. Test Private Endpoint Resolution

From Jump Box or Agent VM:

```bash
# Test PostgreSQL DNS resolution
nslookup psql-erp-prod.postgres.database.azure.com
# Should resolve to private IP in 10.1.6.0/24

# Test Storage Account
nslookup sterprodXXXXXX.blob.core.windows.net
# Should resolve to private IP in 10.1.5.0/24

# Test ACR
nslookup acrerprodXXXXXX.azurecr.io
# Should resolve to private IP in 10.1.5.0/24

# Test Key Vault
nslookup kv-erp-prod-XXXXXX.vault.azure.net
# Should resolve to private IP in 10.1.5.0/24
```

All should resolve to **private IPs** (10.1.x.x), not public IPs.

### 4. Test Database Connection

From Jump Box or Agent VM:

```bash
# Install PostgreSQL client
sudo apt-get update
sudo apt-get install -y postgresql-client

# Connect to database
psql "host=psql-erp-prod.postgres.database.azure.com \
      port=5432 \
      dbname=postgres \
      user=azureadmin \
      sslmode=require"

# Enter password when prompted
```

### 5. Configure AKS Access from Agent VM

SSH to Agent VM from Jump Box:

```bash
# From Jump Box
ssh azureadmin@10.1.4.4

# On Agent VM, install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Get AKS credentials
az aks get-credentials --resource-group rg-erp-prod-aks --name aks-erp-prod --admin

# Test access
kubectl get nodes
```

### 6. Verify Firewall Logs

Go to Azure Portal → Log Analytics → Run query:

```kusto
AzureDiagnostics
| where ResourceType == "AZUREFIREWALLS"
| where TimeGenerated > ago(1h)
| project TimeGenerated, msg_s, Action, Protocol
| order by TimeGenerated desc
| take 100
```

### 7. Deploy Sample Application

```bash
# Create a simple nginx deployment
kubectl create deployment nginx --image=nginx:latest --replicas=2

# Expose via internal load balancer
kubectl expose deployment nginx \
  --type=LoadBalancer \
  --port=80 \
  --annotations service.beta.kubernetes.io/azure-load-balancer-internal=true

# Get the internal IP
kubectl get svc nginx
```

You should get an internal IP from the AKS subnet (10.1.0.0/22).

---

## Troubleshooting

### Issue: Cannot access AKS API

**Symptom**: `kubectl` commands fail with connection timeout

**Solution**:
1. Ensure you're running `kubectl` from Jump Box or Agent VM (connected to VNets)
2. Verify private DNS zone is linked to VNet
3. Check AKS is in private cluster mode

```bash
# Verify DNS resolution
nslookup aks-erp-prod-XXXXX.privatelink.eastus.azmk8s.io

# Should return private IP, not public
```

---

### Issue: Private endpoints not resolving

**Symptom**: `nslookup` returns public IP instead of private IP

**Solution**:
1. Verify private DNS zones are linked to the VNet
2. Check private endpoint is in "Approved" state
3. Ensure you're querying from a VM inside the VNet

```bash
# From Azure CLI
az network private-endpoint show \
  --resource-group rg-erp-prod-spoke \
  --name pe-erp-prod-storage-blob \
  --query 'customDnsConfigs[].ipAddresses'
```

---

### Issue: Firewall blocking legitimate traffic

**Symptom**: Pods cannot reach external services

**Solution**:
1. Check firewall logs in Log Analytics
2. Add required FQDNs to application rules
3. Add required ports to network rules

Edit `5-hub-services.tf` and add rules, then run `terraform apply`.

---

### Issue: PostgreSQL connection refused

**Symptom**: Cannot connect to PostgreSQL from AKS/VMs

**Solution**:
1. Verify PostgreSQL is using delegated subnet (not private endpoint)
2. Check firewall rules (none should be set, uses VNet rules)
3. Verify connection string uses correct FQDN

```bash
# Correct FQDN
psql-erp-prod.postgres.database.azure.com

# NOT the private link FQDN
```

---

### Issue: CMK encryption failing

**Symptom**: Resources fail to deploy with CMK errors

**Solution**:
1. Verify Key Vault RBAC permissions
2. Check managed identity has "Key Vault Crypto Service Encryption User" role
3. Ensure Key Vault allows access from resource subnet

```bash
# Check role assignment
az role assignment list \
  --scope /subscriptions/.../resourceGroups/rg-erp-prod-security/providers/Microsoft.KeyVault/vaults/kv-erp-prod-XXXXXX \
  --query "[].{Principal:principalName, Role:roleDefinitionName}"
```

---

## Next Steps

After infrastructure is deployed:

1. **Deploy Odoo Application**
   - Create Kubernetes manifests for Odoo
   - Configure persistent volumes for Odoo data
   - Connect to PostgreSQL using connection string
   - Store secrets in Key Vault and mount via CSI driver

2. **Configure CI/CD Pipeline**
   - Set up Azure DevOps or GitHub Actions
   - Configure pipeline to build images and push to ACR
   - Deploy to AKS automatically

3. **Enable Additional Monitoring**
   - Configure Azure Monitor for Containers
   - Set up alerts for resource utilization
   - Enable Application Insights for Odoo

4. **Implement Backup Strategy**
   - Configure Velero for AKS backups
   - Verify PostgreSQL automated backups
   - Test restore procedures

5. **Security Hardening**
   - Enable Azure Policy for compliance
   - Configure Azure Defender for Cloud
   - Review and adjust NSG rules
   - Implement Azure Firewall Premium features (optional)

6. **Documentation**
   - Document application deployment procedures
   - Create runbooks for common operations
   - Maintain disaster recovery plan

---

## Summary

This Terraform configuration creates a **production-grade, secure, highly available** ERP infrastructure on Azure with:

✅ **60+ resources** across 7 resource groups
✅ **Hub-spoke network** architecture (10.0.0.0/16 hub, 10.1.0.0/16 spoke)
✅ **Private AKS cluster** with 3-10 autoscaling nodes
✅ **PostgreSQL** with HA, geo-redundant backups, and CMK encryption
✅ **Storage Account** and **Container Registry** with private endpoints
✅ **Azure Firewall** for centralized security and egress control
✅ **Azure Bastion** for secure VM access (no public IPs on VMs)
✅ **Customer-Managed Keys** (optional) for all supported resources
✅ **Private endpoints** for all data services
✅ **Zone-redundant** deployment across 3 availability zones
✅ **Centralized logging** to Log Analytics
✅ **Network isolation** with NSGs on every subnet

**Total Cost**: ~$2,460/month
**Deployment Time**: ~60-75 minutes
**Security Level**: Enterprise-grade with zero trust networking

---

**Document Version**: 1.0
**Last Updated**: November 18, 2025
**Maintained By**: Infrastructure Team
