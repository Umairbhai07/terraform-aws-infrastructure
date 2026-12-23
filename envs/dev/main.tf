locals {
  name = "${var.project_name}-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name       = local.name
  cidr_block = var.vpc_cidr
  az_count   = 2
}

module "web" {
  source = "../../modules/web-server"

  name               = local.name
  vpc_id             = module.network.vpc_id
  subnet_id          = module.network.public_subnet_ids[0]
  instance_type      = var.instance_type
  container_image    = var.container_image
  container_port     = var.container_port
  allowed_http_cidrs = var.allowed_http_cidrs
  container_env = {
    APP_ENV = var.environment
  }
}

# Read-only role so pull requests can run `terraform plan` from GitHub Actions.
module "github_plan_role" {
  source = "../../modules/github-oidc"
  count  = var.github_repository == "" ? 0 : 1

  role_name           = "${local.name}-github-plan"
  github_repositories = [var.github_repository]
  subject_patterns    = ["pull_request", "ref:refs/heads/main"]
  create_provider     = var.create_github_oidc_provider
  managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}

module "budget" {
  source = "../../modules/budget"
  count  = length(var.budget_alert_emails) > 0 ? 1 : 0

  name              = "${local.name}-monthly"
  monthly_limit_usd = var.monthly_budget_usd
  alert_emails      = var.budget_alert_emails
}
