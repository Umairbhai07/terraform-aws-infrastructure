output "role_arn" {
  description = "ARN to use as role-to-assume in aws-actions/configure-aws-credentials."
  value       = aws_iam_role.this.arn
}

output "provider_arn" {
  description = "ARN of the GitHub OIDC provider."
  value       = local.provider_arn
}

output "trusted_subjects" {
  description = "Token subjects the role trusts."
  value       = local.subjects
}
