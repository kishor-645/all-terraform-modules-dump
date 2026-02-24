# ==============================================================================
# HUB SERVICES - FIREWALL, BASTION, JUMP BOX
# ==============================================================================

# ------------------------------------------------------------------------------
# PUBLIC IP FOR AZURE FIREWALL
# ------------------------------------------------------------------------------

resource "azurerm_public_ip" "firewall" {
  name                = "pip-${var.project_name}-${var.environment}-firewall"
  resource_group_name = module.rg_hub_network.rg_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]

  tags = var.tags
}

# ------------------------------------------------------------------------------
# AZURE FIREWALL
# ------------------------------------------------------------------------------

module "azure_firewall" {
  source = "../../modules/Azure-Firewall"

  resource_group_name = module.rg_hub_network.rg_name
  location            = var.location

  firewall_name        = "afw-${var.project_name}-${var.environment}"
  firewall_sku_tier    = var.firewall_sku_tier
  firewall_policy_name = "afwp-${var.project_name}-${var.environment}"

  # Firewall Configuration
  subnet_id        = "${module.hub_vnet.vnet_id}/subnets/AzureFirewallSubnet"
  public_ip_id     = azurerm_public_ip.firewall.id
  zones            = ["1", "2", "3"]

  # Threat Intelligence
  threat_intel_mode = var.firewall_threat_intel_mode

  # Network Rules
  network_rule_collections = [
    {
      name     = "allow-spoke-to-internet"
      priority = 100
      action   = "Allow"
      rules = [
        {
          name                  = "allow-https"
          protocols             = ["TCP"]
          source_addresses      = var.spoke_vnet_address_space
          destination_addresses = ["*"]
          destination_ports     = ["443"]
        },
        {
          name                  = "allow-http"
          protocols             = ["TCP"]
          source_addresses      = var.spoke_vnet_address_space
          destination_addresses = ["*"]
          destination_ports     = ["80"]
        },
        {
          name                  = "allow-dns"
          protocols             = ["UDP"]
          source_addresses      = var.spoke_vnet_address_space
          destination_addresses = ["*"]
          destination_ports     = ["53"]
        }
      ]
    }
  ]

  # Application Rules
  application_rule_collections = [
    {
      name     = "allow-azure-services"
      priority = 100
      action   = "Allow"
      rules = [
        {
          name             = "allow-azure-management"
          source_addresses = var.spoke_vnet_address_space
          protocols = [
            {
              type = "Https"
              port = 443
            }
          ]
          destination_fqdns = [
            "*.azure.com",
            "*.microsoft.com",
            "*.windows.net"
          ]
        }
      ]
    }
  ]

  tags = merge(var.tags, { Purpose = "Hub-Firewall" })
}

# ------------------------------------------------------------------------------
# PUBLIC IP FOR AZURE BASTION
# ------------------------------------------------------------------------------

resource "azurerm_public_ip" "bastion" {
  name                = "pip-${var.project_name}-${var.environment}-bastion"
  resource_group_name = module.rg_hub_network.rg_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = var.tags
}

# ------------------------------------------------------------------------------
# AZURE BASTION
# ------------------------------------------------------------------------------

resource "azurerm_bastion_host" "main" {
  name                = "bas-${var.project_name}-${var.environment}"
  resource_group_name = module.rg_hub_network.rg_name
  location            = var.location

  sku = "Standard"

  ip_configuration {
    name                 = "bastion-ipconfig"
    subnet_id            = "${module.hub_vnet.vnet_id}/subnets/AzureBastionSubnet"
    public_ip_address_id = azurerm_public_ip.bastion.id
  }

  # Standard SKU features
  tunneling_enabled       = true
  ip_connect_enabled      = true
  shareable_link_enabled  = false
  copy_paste_enabled      = true
  file_copy_enabled       = true

  tags = var.tags
}

# ------------------------------------------------------------------------------
# JUMP BOX VIRTUAL MACHINE (LINUX)
# ------------------------------------------------------------------------------

module "jumpbox_vm" {
  source = "../../modules/Linux-Virtual-Machines"

  resource_group_name = module.rg_compute.rg_name
  location            = var.location

  vm_name           = "vm-${var.project_name}-${var.environment}-jumpbox"
  vm_size           = var.jumpbox_vm_size
  admin_username    = var.admin_username
  admin_password    = var.admin_password
  disable_password_authentication = false

  # OS Disk Configuration
  os_disk_caching           = "ReadWrite"
  os_disk_storage_account_type = "Premium_LRS"
  os_disk_size_gb           = 128

  # Source Image
  source_image_publisher = "Canonical"
  source_image_offer     = "0001-com-ubuntu-server-jammy"
  source_image_sku       = "22_04-lts-gen2"
  source_image_version   = "latest"

  # Network Configuration
  subnet_id              = "${module.hub_vnet.vnet_id}/subnets/snet-jumpbox"
  private_ip_allocation  = "Dynamic"

  # No public IP - access via Bastion only
  create_public_ip       = false

  # Security Features
  enable_secure_boot     = true
  enable_vtpm            = true

  # CMK Encryption (optional)
  cmk_enabled                = var.enable_cmk_encryption
  cmk_disk_encryption_set_id = var.enable_cmk_encryption ? azurerm_disk_encryption_set.main[0].id : null

  tags = merge(var.tags, { Purpose = "Jump-Box" })
}
