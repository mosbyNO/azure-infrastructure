variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "norwayeast"
}

variable "resource_group_name" {
  description = "Name of the main resource group"
  type        = string
  default     = "nordstokke-rg"
}

variable "budget_amount" {
  description = "Monthly budget in NOK"
  type        = number
  default     = 1500
}

variable "budget_alert_email" {
  description = "Email for budget alerts"
  type        = string
  default     = "andre.nordstokke@gmail.com"
}
