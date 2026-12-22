resource "azurerm_resource_group" "this" {
  name = var.resource_group_name
  location = var.location
  tags = { managed_by = "terraform", project = "azure-infra-ansible-platform" }
}
module "network" {
  source = "../../modules/network"
  name = var.name_prefix
  location = var.location
  resource_group_name = azurerm_resource_group.this.name
  vnet_cidr = var.vnet_cidr
  subnet_cidr = var.subnet_cidr
  ssh_source_cidr = var.ssh_source_cidr
}
module "linux_vm" {
  source = "../../modules/linux_vm"
  name = "${var.name_prefix}-vm01"
  location = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id = module.network.subnet_id
  vm_size = var.vm_size
  admin_username = var.admin_username
  admin_ssh_public_key = var.admin_ssh_public_key
}
