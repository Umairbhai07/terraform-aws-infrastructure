# Offline: mocked AWS provider, no account needed. Run `terraform test` in this folder.
mock_provider "aws" {
  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    }
  }

  mock_data "aws_iam_openid_connect_provider" {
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

variables {
  role_name           = "test-github"
  github_repositories = ["example-user/example-repo"]
}

run "defaults_trust_main_branch_only" {
  command = plan

  assert {
    condition     = local.subjects == ["repo:example-user/example-repo:ref:refs/heads/main"]
    error_message = "By default only the main branch should be trusted."
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.github) == 1
    error_message = "The provider should be created by default."
  }
}

run "multiple_repos_and_patterns" {
  command = plan

  variables {
    github_repositories = ["a/one", "a/two"]
    subject_patterns    = ["pull_request", "environment:production"]
  }

  assert {
    condition     = length(local.subjects) == 4 && contains(local.subjects, "repo:a/two:environment:production")
    error_message = "Each repo should be combined with each pattern."
  }
}

run "reuses_existing_provider" {
  command = plan

  variables {
    create_provider = false
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.github) == 0
    error_message = "No provider should be created when reusing."
  }
}

run "rejects_wildcard_subject" {
  command = plan

  variables {
    subject_patterns = ["*"]
  }

  expect_failures = [var.subject_patterns]
}
