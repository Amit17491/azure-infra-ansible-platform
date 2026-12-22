variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "name_prefix" { type = string }
variable "vnet_cidr" { type = string }
variable "subnet_cidr" { type = string }
variable "ssh_source_cidr" { type = string }
variable "vm_size" { type = string }
variable "admin_username" { type = string }
variable "admin_ssh_public_key" { type = string, sensitive = true }
