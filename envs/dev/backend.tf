# Remote state in S3 with native lock files (Terraform 1.10+; no DynamoDB table needed).
# Settings come from backend.hcl:  terraform init -backend-config=backend.hcl
# To try the stack with local state instead, delete this file.
terraform {
  backend "s3" {}
}
