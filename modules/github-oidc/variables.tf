variable "role_name" {
  description = "Name of the IAM role GitHub Actions will assume."
  type        = string
}

variable "github_repositories" {
  description = "Repositories allowed to assume the role, as owner/name."
  type        = list(string)

  validation {
    condition     = length(var.github_repositories) > 0 && alltrue([for r in var.github_repositories : can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", r))])
    error_message = "List at least one repository, each as owner/name (no wildcards in the owner/name)."
  }
}

variable "subject_patterns" {
  description = "What part of each repository may assume the role, matched against the token's sub claim after repo:owner/name:. Default: main branch only."
  type        = list(string)
  default     = ["ref:refs/heads/main"]

  validation {
    condition     = length(var.subject_patterns) > 0 && !contains(var.subject_patterns, "*")
    error_message = "Give at least one pattern, and don't use a bare \"*\", which would trust every branch, tag and pull request."
  }
}

variable "create_provider" {
  description = "Create the GitHub OIDC provider. An AWS account can hold only one per URL; set false to reuse an existing one."
  type        = bool
  default     = true
}

variable "managed_policy_arns" {
  description = "Managed policies to attach to the role."
  type        = list(string)
  default     = []
}

variable "inline_policy_json" {
  description = "Optional inline policy document (JSON) for least-privilege access."
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Maximum session length in seconds."
  type        = number
  default     = 3600
}

variable "tags" {
  description = "Extra tags."
  type        = map(string)
  default     = {}
}
