terraform {
  backend "azurerm" {
    resource_group_name  = "rg-cloudshell"
    storage_account_name = "stcs179422816611490"
    container_name       = "tfstate"
    key                  = "lab.tfstate"
    use_azuread_auth     = true
  }
}
