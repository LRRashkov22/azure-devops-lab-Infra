variable "vm_name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "vm_size" {
  type    = string
  default = "Standard_B2s_v2"
}

variable "admin_username" {
  type    = string
  default = "azureadmin"
}

variable "admin_ssh_public_key" {
  type = string
}

variable "create_public_ip" {
  type    = bool
  default = false
}

variable "private_ip_address" {
  description = "Static private IP address assigned to the VM NIC"
  type        = string
}
