variable "aws_region" {
  description = "Region for the state bucket."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix for the bucket name."
  type        = string
  default     = "platform"
}

variable "noncurrent_version_days" {
  description = "Days to keep old versions of state files."
  type        = number
  default     = 90
}
