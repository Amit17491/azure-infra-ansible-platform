output "private_ip_address" { value = azurerm_network_interface.this.private_ip_address }
output "vm_name" { value = azurerm_linux_virtual_machine.this.name }
