# Offline: mocked AWS provider, no account needed. Run `terraform test` in this folder.
mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b", "us-east-1c"]
    }
  }
}

variables {
  name = "test"
}

run "two_public_and_two_private_subnets_by_default" {
  command = plan

  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private) == 2
    error_message = "Expected 2 public and 2 private subnets."
  }

  assert {
    condition     = aws_subnet.public[0].cidr_block == "10.20.0.0/24" && aws_subnet.private[0].cidr_block == "10.20.100.0/24"
    error_message = "Subnet ranges are not carved as expected."
  }

  assert {
    condition     = aws_subnet.public[0].availability_zone != aws_subnet.public[1].availability_zone
    error_message = "Public subnets must be in different availability zones."
  }
}

run "private_subnets_can_be_turned_off" {
  command = plan

  variables {
    create_private_subnets = false
  }

  assert {
    condition     = length(aws_subnet.private) == 0 && length(aws_route_table.private) == 0
    error_message = "No private subnets or route table expected."
  }
}

run "rejects_non_16_cidr" {
  command = plan

  variables {
    cidr_block = "10.0.0.0/24"
  }

  expect_failures = [var.cidr_block]
}
