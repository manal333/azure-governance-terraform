variable "subscription_id" {
  type        = string
  description = "Target Azure Subscription ID."
}

variable "alert_email" {
  type        = string
  description = "Email address for budget threshold notifications."
}

variable "user_password" {
  type        = string
  sensitive   = true
  description = "Initial password for lab Entra ID users (forced change on first login)."
}

variable "location" {
  type        = string
  default     = "northeurope"
  description = "Allowed Azure region for resources and policy enforcement."
}

variable "add_tags" {
  type        = bool
  default     = false
  description = "Toggle Department tags on VNets (false = before compliance, true = after)."
}

variable "budget_amount" {
  type        = number
  default     = 10
  description = "Monthly subscription budget threshold."
}

variable "budget_start_date" {
  type        = string
  default     = "2027-01-01T00:00:00Z"
  description = "Budget start timestamp in RFC3339 UTC format."
}