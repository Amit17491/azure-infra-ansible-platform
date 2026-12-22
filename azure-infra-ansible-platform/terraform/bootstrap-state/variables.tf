variable "location" { type = string }
variable "state_resource_group_name" { type = string }
variable "state_storage_account_name" {
  type = string
  validation {
    condition = can(regex("^[a-z0-9]{3,24}$", var.state_storage_account_name))
    error_message = "Use 3-24 lowercase alphanumeric characters."
  }
}
variable "state_container_name" { type = string }
