# AWS infrastructure with Terraform

Reusable Terraform modules for a small, low-cost AWS setup, plus a `dev` environment that wires them together: a VPC, a Docker web server on EC2 you reach without SSH, a GitHub OIDC role for CI, and a monthly budget alert. State lives in S3 with native locking.

[![Terraform](https://github.com/Umairbhai07/terraform-aws-infrastructure/actions/workflows/terraform.yml/badge.svg)](https://github.com/Umairbhai07/terraform-aws-infrastructure/actions/workflows/terraform.yml)

## Highlights

- **Module design:** small, single-purpose modules with validated inputs, sensible defaults and documented outputs.
- **Remote state done right:** a one-time `bootstrap/` stack creates a versioned, encrypted, TLS-only S3 bucket; stacks use S3 native lock files (Terraform 1.10+, no DynamoDB table).
- **Secure defaults:** IMDSv2 only, encrypted disks, no SSH (AWS Systems Manager Session Manager instead), locked-down default security group, least-privilege roles.
- **CI without stored keys:** GitHub Actions runs fmt, validate, `terraform test` and tflint on every change, and a read-only `terraform plan` on pull requests through GitHub OIDC.
- **Testing:** 15 offline `terraform test` cases with a mocked AWS provider, so checks run without an AWS account.
- **Cost awareness:** no NAT gateway, free-tier instance size, budget alerts, and a clear teardown.

## Architecture

```mermaid
flowchart TB
    subgraph gh [GitHub]
        pr[Pull request] --> wf[Terraform workflow:<br/>fmt, validate, test, tflint]
        wf --> plan[terraform plan<br/>read-only role]
    end

    subgraph aws [AWS account]
        subgraph boot [bootstrap stack]
            s3[(S3 state bucket<br/>versioned, encrypted,<br/>native lock file)]
        end

        subgraph vpc [VPC 10.20.0.0/16]
            subgraph pubA [public subnet AZ a]
                ec2[EC2 t3.micro<br/>Amazon Linux 2023<br/>Docker container on :80]
            end
            pubB[public subnet AZ b]
            privA[private subnet AZ a]
            privB[private subnet AZ b]
        end

        igw[Internet gateway]
        ssm[Systems Manager<br/>Session Manager]
        oidc[IAM OIDC provider +<br/>plan role]
        budget[AWS Budgets<br/>80% forecast / 100% actual]
    end

    user([Visitor]) -->|HTTP :80| igw --> ec2
    admin([You]) -->|aws ssm start-session| ssm --> ec2
    plan -->|OIDC| oidc
    plan -->|read state| s3
    budget -->|email| admin
```

## Layout

```text
.
├── bootstrap/            S3 bucket for remote state (run once per account, local state)
├── modules/
│   ├── network/          VPC, public + private subnets, IGW, route tables
│   ├── web-server/       EC2 + Docker container, Session Manager, security group
│   ├── github-oidc/      GitHub Actions OIDC provider + IAM role
│   └── budget/           monthly cost budget with email alerts
├── envs/dev/             the dev environment: uses all four modules
│   ├── dev.tfvars        non-secret settings (committed)
│   └── private.auto.tfvars.example   personal values such as your email (git-ignored)
├── .github/workflows/terraform.yml
├── .tflint.hcl
└── Makefile
```

Each module has its own README and `tests/` folder.

## Try it without an AWS account

You need Terraform 1.10 or newer (and tflint for `make lint`).

```bash
make check     # fmt check, validate every folder, run all tests, lint
```

The tests use `mock_provider "aws"`, so nothing is created and no credentials are needed. They check things like subnet layout, IMDSv2, disk encryption, ECR access only for private images, that the OIDC role refuses a bare `*` subject, and that the dev stack only adds the optional pieces when asked.

## Deploy it

You need an AWS account and the AWS CLI v2 signed in (`aws sts get-caller-identity`).

1. **Create the state bucket (once per account).**

   ```bash
   make bootstrap
   terraform -chdir=bootstrap output -raw backend_hcl > envs/dev/backend.hcl
   ```

2. **Set your values.** Edit `envs/dev/dev.tfvars` (region, who can reach port 80, which image to run). For the budget alert, copy `envs/dev/private.auto.tfvars.example` to `private.auto.tfvars` and add your email; that file is git-ignored.

3. **Plan and apply.**

   ```bash
   make init
   make plan
   make apply
   ```

   The output shows `web_url`. Give the instance a minute or two to install Docker and start the container.

4. **Connect without SSH** (needs the [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html)):

   ```bash
   aws ssm start-session --target "$(terraform -chdir=envs/dev output -raw instance_id)"
   sudo docker ps
   ```

### Run pulse-api instead of nginx

The app from the [aws-serverless-cicd-pipeline](https://github.com/Umairbhai07/aws-serverless-cicd-pipeline) repo runs here unchanged. In `dev.tfvars`:

```hcl
container_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/pulse-api:<tag>"
container_port  = 8080
```

The module notices the private ECR image and gives the instance read-only ECR access.

### Turn on `terraform plan` for pull requests

1. In `dev.tfvars`, set `github_repository = "Umairbhai07/terraform-aws-infrastructure"`. If your account already has the GitHub OIDC provider (for example from [aws-serverless-cicd-pipeline](https://github.com/Umairbhai07/aws-serverless-cicd-pipeline)), also set `create_github_oidc_provider = false`. Then `make plan apply`.
2. In GitHub, open **Settings → Secrets and variables → Actions** and add:
   - variables `AWS_PLAN_ROLE_ARN` (from the `github_plan_role_arn` output), `TF_STATE_BUCKET` (from `bootstrap`) and `AWS_REGION`;
   - optionally a secret `BUDGET_ALERT_EMAILS` holding a JSON list such as `["you@example.com"]`, so the plan matches your local runs.
3. Open a pull request. The plan appears in the job summary.

The plan role has AWS's `ReadOnlyAccess` policy and trusts only pull requests and the `main` branch of this repository. Applying stays a manual step on your machine.

## Cost notes

Prices are for us-east-1. Check the [AWS Free Tier](https://aws.amazon.com/free/) page for your account: accounts created after mid-2025 get a credit-based free plan rather than 12 months of free usage.

| Resource | Cost |
|---|---|
| VPC, subnets, route tables, internet gateway, security groups | Free |
| EC2 t3.micro | Free-tier eligible; otherwise about $0.0104/hour (about $7.60/month) |
| Public IPv4 address | About $0.005/hour (about $3.60/month), unless covered by your free tier |
| EBS gp3, 8 GB | About $0.64/month, unless covered by your free tier |
| S3 state bucket | A few cents at most |
| AWS Budgets | First two budgets are free |
| NAT gateway | Not created (it would be about $32/month plus data) |

Outside the free tier the dev stack costs roughly **$12 a month** while it is running. Destroy it when you no longer need it.

## Teardown

```bash
make destroy                       # removes everything in envs/dev
```

The state bucket has `prevent_destroy` so you don't lose state history by accident. To remove it too, delete that line in `bootstrap/main.tf`, empty the bucket (including old versions) and run `terraform -chdir=bootstrap destroy`.

## Author

Built and maintained by [@Umairbhai07](https://github.com/Umairbhai07).

## License

MIT, see [LICENSE](LICENSE).
