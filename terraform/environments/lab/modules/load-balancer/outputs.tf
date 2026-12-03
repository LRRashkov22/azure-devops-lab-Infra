output "public_ip_address" {
  value = azurerm_public_ip.ingress-IP.ip_address
}

output "load_balancer_id" {
  value = azurerm_lb.ingress-LB.id
}
