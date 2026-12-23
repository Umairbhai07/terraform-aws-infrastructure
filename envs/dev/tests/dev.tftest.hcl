# Offline check that the dev stack wires its modules together.
# Run: terraform init -backend=false && terraform test -var-file=dev.tfvars
mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b"]
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_ssm_parameter" {
    defaults = {
      insecure_value = "ami-0123456789abcdef0"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/mock"
    }
  }

  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

run "default_stack_has_no_optional_extras" {
  command = plan

  assert {
    condition     = length(module.github_plan_role) == 0 && length(module.budget) == 0
    error_message = "The plan role and budget should be off until configured."
  }
}

run "optional_plan_role_and_budget" {
  command = plan

  variables {
    github_repository   = "example-user/terraform-aws-infrastructure"
    budget_alert_emails = ["alerts@example.com"]
  }

  assert {
    condition     = length(module.github_plan_role) == 1 && length(module.budget) == 1
    error_message = "Setting the repository and an email should add the plan role and the budget."
  }
}
