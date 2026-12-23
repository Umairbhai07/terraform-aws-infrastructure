# Offline: mocked AWS provider, no account needed. Run `terraform test` in this folder.
mock_provider "aws" {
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
}

variables {
  name      = "test"
  vpc_id    = "vpc-0123456789abcdef0"
  subnet_id = "subnet-0123456789abcdef0"
}

run "secure_instance_defaults" {
  command = plan

  assert {
    condition     = aws_instance.web.metadata_options[0].http_tokens == "required"
    error_message = "IMDSv2 must be required."
  }

  assert {
    condition     = aws_instance.web.root_block_device[0].encrypted
    error_message = "Root volume must be encrypted."
  }

  assert {
    condition     = aws_instance.web.instance_type == "t3.micro"
    error_message = "Default instance type should be free-tier friendly."
  }

  assert {
    condition     = length(aws_iam_role_policy_attachment.ecr_read) == 0
    error_message = "A public image should not get ECR permissions."
  }

  assert {
    condition     = strcontains(aws_instance.web.user_data, "public.ecr.aws/nginx/nginx:stable-alpine")
    error_message = "User data should run the configured image."
  }
}

run "private_ecr_image_gets_pull_access" {
  command = plan

  variables {
    container_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/pulse-api:abc123"
    container_port  = 8080
  }

  assert {
    condition     = length(aws_iam_role_policy_attachment.ecr_read) == 1
    error_message = "A private ECR image needs read-only ECR access."
  }

  assert {
    condition     = strcontains(aws_instance.web.user_data, "docker login") && strcontains(aws_instance.web.user_data, "-p 80:8080")
    error_message = "User data should log in to ECR and publish the container port on 80."
  }
}

run "one_ingress_rule_per_cidr" {
  command = plan

  variables {
    allowed_http_cidrs = ["203.0.113.10/32", "198.51.100.0/24"]
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.http) == 2
    error_message = "Expected one HTTP rule per allowed range."
  }
}

run "rejects_quotes_in_env_values" {
  command = plan

  variables {
    container_env = { GREETING = "it's" }
  }

  expect_failures = [var.container_env]
}
