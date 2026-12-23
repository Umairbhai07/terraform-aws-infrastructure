# Offline: mocked AWS provider, no account needed. Run `terraform test` in this folder.
mock_provider "aws" {}

variables {
  name         = "test-monthly"
  alert_emails = ["alerts@example.com"]
}

run "monthly_cost_budget_with_two_alerts" {
  command = plan

  assert {
    condition     = aws_budgets_budget.monthly.limit_amount == "5.00" && aws_budgets_budget.monthly.time_unit == "MONTHLY"
    error_message = "Expected a $5 monthly budget by default."
  }

  assert {
    condition     = length(aws_budgets_budget.monthly.notification) == 2
    error_message = "Expected a forecast alert and an actual-spend alert."
  }
}

run "rejects_bad_email" {
  command = plan

  variables {
    alert_emails = ["not-an-email"]
  }

  expect_failures = [var.alert_emails]
}
