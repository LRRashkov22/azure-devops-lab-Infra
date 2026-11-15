variable "main_resource_group_name" {
  type        = string
  description = "Main RG Name"
}

variable "location" {
  type        = string
  description = "Azure region"
}

variable "vnet_addresses_space" {
  type = list(string)
}

variable "management_subnet" {
  type = list(string)
}

variable "kubernetes_subnet" {
  type = list(string)
}

variable "admin_ip" {
  description = "Administrator public IP"
  type        = string
}

variable "admin_ssh_public_key" {
  description = "SSH public key for Linux VMs"
  type        = string
}