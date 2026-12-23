variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix for resources."
  type        = string
  default     = "platform"
}

variable "environment" {
  description = "Environment name, used in names and tags."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "VPC IPv4 range (/16)."
  type        = string
  default     = "10.20.0.0/16"
}

variable "instance_type" {
  description = "EC2 instance type for the web server."
  type        = string
  default     = "t3.micro"
}

variable "container_image" {
  description = "Container image the web server runs. Try the pulse-api image from the aws-serverless-cicd-pipeline repo."
  type        = string
  default     = "public.ecr.aws/nginx/nginx:stable-alpine"
}

variable "container_port" {
  description = "Port the container listens on."
  type        = number
  default     = 80
}

variable "allowed_http_cidrs" {
  description = "Who may reach the web server on port 80."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "github_repository" {
  description = "This repository (owner/name). When set, a read-only role is created so pull requests can run terraform plan in GitHub Actions."
  type        = string
  default     = ""
}

variable "create_github_oidc_provider" {
  description = "Create the GitHub OIDC provider. Set false if the account already has one."
  type        = bool
  default     = true
}

variable "budget_alert_emails" {
  description = "Emails for the monthly budget alert. Leave empty to skip the budget."
  type        = list(string)
  default     = []
}

variable "monthly_budget_usd" {
  description = "Monthly budget in USD."
  type        = number
  default     = 5
}
