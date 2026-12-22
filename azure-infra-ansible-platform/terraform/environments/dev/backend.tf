terraform {
  backend "azurerm" {
    resource_group_name = "<STATE_RESOURCE_GROUP>"
    storage_account_name = "<STATE_STORAGE_ACCOUNT>"
    container_name = "<STATE_CONTAINER>"
    key = "azure-platform-dev.tfstate"
    use_oidc = true
  }
}
