.PHONY: help fmt validate test lint check bootstrap init plan apply destroy

ENV ?= dev
ROOTS := bootstrap envs/dev
MODULES := $(wildcard modules/*)

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-10s %s\n", $$1, $$2}'

fmt: ## Format all Terraform files
	terraform fmt -recursive

validate: ## Validate every root and module (no AWS account needed)
	@for d in $(ROOTS) $(MODULES); do \
	  echo "== $$d"; \
	  terraform -chdir=$$d init -backend=false -input=false >/dev/null && terraform -chdir=$$d validate || exit 1; \
	done

test: ## Run module and stack tests with a mocked AWS provider
	@for d in $(MODULES); do echo "== $$d"; terraform -chdir=$$d test || exit 1; done
	terraform -chdir=envs/dev init -backend=false -input=false >/dev/null
	terraform -chdir=envs/dev test -var-file=dev.tfvars

lint: ## tflint (core + AWS rules)
	tflint --init && tflint --recursive --config=$(CURDIR)/.tflint.hcl

check: ## fmt check + validate + test + lint
	terraform fmt -check -recursive && $(MAKE) validate test lint

bootstrap: ## Create the S3 state bucket (once per account)
	terraform -chdir=bootstrap init && terraform -chdir=bootstrap apply

init: ## Init envs/$(ENV) with the S3 backend
	terraform -chdir=envs/$(ENV) init -backend-config=backend.hcl

plan: ## Plan envs/$(ENV)
	terraform -chdir=envs/$(ENV) plan -var-file=$(ENV).tfvars -out=tfplan

apply: ## Apply the saved plan
	terraform -chdir=envs/$(ENV) apply tfplan

destroy: ## Destroy envs/$(ENV)
	terraform -chdir=envs/$(ENV) destroy -var-file=$(ENV).tfvars
