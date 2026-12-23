output "web_url" {
  description = "Open this in a browser (allow 1-2 minutes after apply for Docker to start)."
  value       = module.web.url
}

output "instance_id" {
  description = "Connect without SSH: aws ssm start-session --target <id>"
  value       = module.web.instance_id
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = module.network.vpc_id
}

output "github_plan_role_arn" {
  description = "Save as the AWS_PLAN_ROLE_ARN repository variable to enable plans on pull requests."
  value       = try(module.github_plan_role[0].role_arn, null)
}
