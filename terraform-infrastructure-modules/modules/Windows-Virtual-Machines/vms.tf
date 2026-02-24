resource "azurerm_windows_virtual_machine" "vm" {
  name                  = var.vm_name
  location              = var.location
  resource_group_name   = var.resource_group_name
  network_interface_ids = [azurerm_network_interface.nic.id]
  size                  = var.vm_size
  availability_set_id   = var.availability_set_id
  zone                  = var.zone

  # Admin Credentials
  admin_username = var.vm_admin_username
  admin_password = var.vm_admin_password

  # Security Settings
  encryption_at_host_enabled = var.encryption_at_host_enabled
  secure_boot_enabled        = var.secure_boot_enabled
  vtpm_enabled               = var.vtpm_enabled
  patch_mode                 = var.patch_mode
  hotpatching_enabled        = var.hotpatching_enabled

  # License Type (Hybrid Benefit)
  license_type = var.license_type

  # Source Image
  source_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = var.image_version
  }

  # OS Disk with Optional CMK Encryption
  os_disk {
    name                   = "${var.vm_name}-osdisk"
    caching                = var.os_disk_caching
    storage_account_type   = var.os_disk_storage_account_type
    disk_size_gb           = var.os_disk_size_gb
    disk_encryption_set_id = var.cmk_enabled ? var.cmk_disk_encryption_set_id : null
  }

  # Identity
  identity {
    type         = var.identity_type
    identity_ids = var.identity_type == "UserAssigned" || var.identity_type == "SystemAssigned, UserAssigned" ? var.identity_ids : null
  }

  # Boot Diagnostics
  dynamic "boot_diagnostics" {
    for_each = var.boot_diagnostics_enabled ? [1] : []
    content {
      storage_account_uri = var.boot_diagnostics_storage_account_uri
    }
  }

  tags = var.tags
}
