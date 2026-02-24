output "postgresql_flexible_server_id" {
  description = "The ID of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.postgresql_flexible_server.id
}

output "postgresql_flexible_server_name" {
  description = "The name of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.postgresql_flexible_server.name
}

output "postgresql_flexible_server_fqdn" {
  description = "The fully qualified domain name of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.postgresql_flexible_server.fqdn
}

output "postgresql_flexible_server_public_network_access_enabled" {
  description = "Whether public network access is enabled"
  value       = azurerm_postgresql_flexible_server.postgresql_flexible_server.public_network_access_enabled
}
