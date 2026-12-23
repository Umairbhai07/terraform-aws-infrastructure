variable "name" {
  description = "Name prefix for the server and its security group and role."
  type        = string
}

variable "vpc_id" {
  description = "VPC to launch into."
  type        = string
}

variable "subnet_id" {
  description = "Public subnet for the instance."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type. t3.micro is free-tier eligible in most regions (t2.micro in a few)."
  type        = string
  default     = "t3.micro"
}

variable "architecture" {
  description = "CPU architecture for the Amazon Linux 2023 AMI: x86_64 or arm64 (use arm64 with t4g types)."
  type        = string
  default     = "x86_64"

  validation {
    condition     = contains(["x86_64", "arm64"], var.architecture)
    error_message = "Use x86_64 or arm64."
  }
}

variable "root_volume_gb" {
  description = "Root disk size in GB (gp3, encrypted)."
  type        = number
  default     = 8
}

variable "container_image" {
  description = "Image to run. Private ECR images work too; the instance gets read-only ECR access automatically."
  type        = string
  default     = "public.ecr.aws/nginx/nginx:stable-alpine"
}

variable "container_port" {
  description = "Port the container listens on. It is published on port 80."
  type        = number
  default     = 80
}

variable "container_env" {
  description = "Environment variables for the container. Do not put secrets here: user data is readable from the instance."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k, v in var.container_env : can(regex("^[A-Z_][A-Z0-9_]*$", k)) && !can(regex("'", v))])
    error_message = "Keys must be UPPER_SNAKE_CASE and values must not contain single quotes."
  }
}

variable "allowed_http_cidrs" {
  description = "IPv4 ranges allowed to reach port 80. Narrow this to your own IP for a private setup."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "tags" {
  description = "Extra tags for every resource."
  type        = map(string)
  default     = {}
}

variable "read_only_root_fs" {
  description = "Run the container with a read-only root filesystem (writable paths come from tmpfs_paths)."
  type        = bool
  default     = true
}

variable "tmpfs_paths" {
  description = "In-memory writable paths inside the container. The defaults suit nginx and the pulse-api app."
  type        = list(string)
  default     = ["/tmp", "/var/cache/nginx", "/var/run"]
}
