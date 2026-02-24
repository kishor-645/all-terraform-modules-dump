# ==============================================================================
# NETWORKING - HUB AND SPOKE ARCHITECTURE
# ==============================================================================

# ------------------------------------------------------------------------------
# HUB VIRTUAL NETWORK
# ------------------------------------------------------------------------------

module "hub_vnet" {
  source = "../../modules/Vnet"

  resource_group_name = module.rg_hub_network.rg_name
  location            = var.location
  vnet_name           = "vnet-${var.project_name}-${var.environment}-hub"
  address_space       = var.hub_vnet_address_space

  subnets = {
    AzureFirewallSubnet = {
      address_prefixes = [var.firewall_subnet_prefix]
    }
    AzureBastionSubnet = {
      address_prefixes = [var.bastion_subnet_prefix]
    }
    snet-jumpbox = {
      address_prefixes = [var.jumpbox_subnet_prefix]
    }
  }

  tags = merge(var.tags, { Network = "Hub" })
}

# ------------------------------------------------------------------------------
# SPOKE VIRTUAL NETWORK
# ------------------------------------------------------------------------------

module "spoke_vnet" {
  source = "../../modules/Vnet"

  resource_group_name = module.rg_spoke_network.rg_name
  location            = var.location
  vnet_name           = "vnet-${var.project_name}-${var.environment}-spoke"
  address_space       = var.spoke_vnet_address_space

  subnets = {
    snet-aks = {
      address_prefixes = [var.aks_subnet_prefix]
    }
    snet-agent-vm = {
      address_prefixes = [var.agent_vm_subnet_prefix]
    }
    snet-private-endpoints = {
      address_prefixes = [var.private_endpoint_subnet_prefix]
    }
  }

  tags = merge(var.tags, { Network = "Spoke" })
}

# ------------------------------------------------------------------------------
# VNET PEERING - HUB TO SPOKE
# ------------------------------------------------------------------------------

module "vnet_peering_hub_to_spoke" {
  source = "../../modules/Vnet-peering"

  resource_group_name = module.rg_hub_network.rg_name

  peering_name_1_to_2         = "peer-hub-to-spoke"
  vnet_1_name                 = module.hub_vnet.vnet_name
  vnet_1_id                   = module.hub_vnet.vnet_id
  vnet_2_id                   = module.spoke_vnet.vnet_id
  allow_forwarded_traffic_1_to_2    = true
  allow_gateway_transit_1_to_2      = false
  use_remote_gateways_1_to_2        = false

  peering_name_2_to_1         = "peer-spoke-to-hub"
  vnet_2_name                 = module.spoke_vnet.vnet_name
  resource_group_name_2       = module.rg_spoke_network.rg_name
  allow_forwarded_traffic_2_to_1    = true
  allow_gateway_transit_2_to_1      = false
  use_remote_gateways_2_to_1        = false
}

# ------------------------------------------------------------------------------
# NETWORK SECURITY GROUPS
# ------------------------------------------------------------------------------

# NSG for Jump Box Subnet
resource "azurerm_network_security_group" "jumpbox" {
  name                = "nsg-jumpbox"
  resource_group_name = module.rg_hub_network.rg_name
  location            = var.location

  # Allow SSH from Bastion
  security_rule {
    name                       = "Allow-SSH-From-Bastion"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.bastion_subnet_prefix
    destination_address_prefix = "*"
  }

  # Allow RDP from Bastion (if Windows)
  security_rule {
    name                       = "Allow-RDP-From-Bastion"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = var.bastion_subnet_prefix
    destination_address_prefix = "*"
  }

  # Deny all other inbound
  security_rule {
    name                       = "Deny-All-Inbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = var.tags
}

# NSG for AKS Subnet
resource "azurerm_network_security_group" "aks" {
  name                = "nsg-aks"
  resource_group_name = module.rg_spoke_network.rg_name
  location            = var.location

  # Allow inbound from Internal Load Balancer
  security_rule {
    name                       = "Allow-LoadBalancer"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  # Allow traffic within AKS subnet
  security_rule {
    name                       = "Allow-AKS-Internal"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = var.aks_subnet_prefix
    destination_address_prefix = "*"
  }

  tags = var.tags
}

# NSG for Agent VM Subnet
resource "azurerm_network_security_group" "agent_vm" {
  name                = "nsg-agent-vm"
  resource_group_name = module.rg_spoke_network.rg_name
  location            = var.location

  # Allow SSH from Jump Box
  security_rule {
    name                       = "Allow-SSH-From-JumpBox"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.jumpbox_subnet_prefix
    destination_address_prefix = "*"
  }

  tags = var.tags
}

# NSG for Private Endpoints Subnet
resource "azurerm_network_security_group" "private_endpoints" {
  name                = "nsg-private-endpoints"
  resource_group_name = module.rg_spoke_network.rg_name
  location            = var.location

  # Allow all from spoke VNet
  security_rule {
    name                       = "Allow-Spoke-VNet"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }

  tags = var.tags
}

# ------------------------------------------------------------------------------
# NSG ASSOCIATIONS
# ------------------------------------------------------------------------------

resource "azurerm_subnet_network_security_group_association" "jumpbox" {
  subnet_id                 = "${module.hub_vnet.vnet_id}/subnets/snet-jumpbox"
  network_security_group_id = azurerm_network_security_group.jumpbox.id
}

resource "azurerm_subnet_network_security_group_association" "aks" {
  subnet_id                 = "${module.spoke_vnet.vnet_id}/subnets/snet-aks"
  network_security_group_id = azurerm_network_security_group.aks.id
}

resource "azurerm_subnet_network_security_group_association" "agent_vm" {
  subnet_id                 = "${module.spoke_vnet.vnet_id}/subnets/snet-agent-vm"
  network_security_group_id = azurerm_network_security_group.agent_vm.id
}

resource "azurerm_subnet_network_security_group_association" "private_endpoints" {
  subnet_id                 = "${module.spoke_vnet.vnet_id}/subnets/snet-private-endpoints"
  network_security_group_id = azurerm_network_security_group.private_endpoints.id
}
