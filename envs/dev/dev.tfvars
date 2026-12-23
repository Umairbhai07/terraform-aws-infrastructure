# Non-secret settings for the dev environment. This file is committed so
# local runs and the pull-request plan in GitHub Actions use the same values.
aws_region   = "us-east-1"
project_name = "platform"
environment  = "dev"

# Narrow to your own IP for a private setup, e.g. ["203.0.113.10/32"]
allowed_http_cidrs = ["0.0.0.0/0"]

# Run the pulse-api image from aws-serverless-cicd-pipeline instead of nginx:
# container_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/pulse-api:<tag>"
# container_port  = 8080

# Set to this repository to let pull requests run `terraform plan` via OIDC.
# github_repository           = "Umairbhai07/terraform-aws-infrastructure"
# create_github_oidc_provider = true   # false if the account already has it

monthly_budget_usd = 5
