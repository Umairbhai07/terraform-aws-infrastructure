variable "name" {
  description = "Budget name."
  type        = string
}

variable "monthly_limit_usd" {
  description = "Monthly cost limit in US dollars."
  type        = number
  default     = 5

  validation {
    condition     = var.monthly_limit_usd > 0
    error_message = "The limit must be more than zero."
  }
}

variable "alert_emails" {
  description = "Email addresses that get alerts at 80% forecast and 100% actual spend."
  type        = list(string)

  validation {
    condition     = length(var.alert_emails) > 0 && alltrue([for e in var.alert_emails : can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", e))])
    error_message = "Give at least one valid email address."
  }
}

variable "tags" {
  description = "Extra tags."
  type        = map(string)
  default     = {}
}
