# github-oidc

IAM role that GitHub Actions can assume through OpenID Connect, so workflows get short-lived AWS credentials and no access keys are stored in GitHub.

```hcl
module "deploy_role" {
  source              = "../../modules/github-oidc"
  role_name           = "my-app-github-deploy"
  github_repositories = ["your-user/your-repo"]
  subject_patterns    = ["ref:refs/heads/main"] # default
  inline_policy_json  = data.aws_iam_policy_document.deploy.json
}
```

`subject_patterns` are matched against the token's `sub` claim after `repo:<owner>/<name>:`. Examples: `ref:refs/heads/main`, `pull_request`, `environment:production`, `ref:refs/tags/v*`. A bare `*` is rejected because it would trust every branch, tag and pull request.

An AWS account can have only one GitHub OIDC provider; set `create_provider = false` to reuse it.

Outputs: `role_arn`, `provider_arn`, `trusted_subjects`.
