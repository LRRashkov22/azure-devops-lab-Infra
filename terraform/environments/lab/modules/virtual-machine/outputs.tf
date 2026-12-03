output "private_ip" {
  value = azurerm_network_interface.this.private_ip_address
}

output "public_ip" {
  value = try(azurerm_public_ip.this[0].ip_address, null)
}

output "network-nic-id" {
  value = azurerm_network_interface.this.id
}
