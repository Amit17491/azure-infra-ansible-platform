resource "azurerm_virtual_network" "this" {
  name = "${var.name}-vnet"
  location = var.location
  resource_group_name = var.resource_group_name
  address_space = [var.vnet_cidr]
}
resource "azurerm_subnet" "this" {
  name = "${var.name}-subnet"
  resource_group_name = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes = [var.subnet_cidr]
}
resource "azurerm_network_security_group" "this" {
  name = "${var.name}-nsg"
  location = var.location
  resource_group_name = var.resource_group_name
  security_rule {
    name = "AllowSSHFromManagement"
    priority = 100
    direction = "Inbound"
    access = "Allow"
    protocol = "Tcp"
    source_port_range = "*"
    destination_port_range = "22"
    source_address_prefix = var.ssh_source_cidr
    destination_address_prefix = "*"
  }
  security_rule {
    name = "DenyOtherInbound"
    priority = 4096
    direction = "Inbound"
    access = "Deny"
    protocol = "*"
    source_port_range = "*"
    destination_port_range = "*"
    source_address_prefix = "*"
    destination_address_prefix = "*"
  }
}
resource "azurerm_subnet_network_security_group_association" "this" {
  subnet_id = azurerm_subnet.this.id
  network_security_group_id = azurerm_network_security_group.this.id
}
