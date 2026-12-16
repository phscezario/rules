# Terraform Standard

## Formatting and structure (MUST)

- Run `terraform fmt` (2-space indentation, aligned `=`); CI enforces `terraform fmt -check -recursive`.
- One root module per deployable environment/stack; reusable modules under `modules/<name>` with explicit `variables.tf`, `outputs.tf`, `versions.tf`, `main.tf`, `README.md`.
- Providers and Terraform version pinned in `versions.tf` with `required_version` and `required_providers` constraints (`~>` or exact); commit `.terraform.lock.hcl`.
- Resources use `snake_case` names; variables and outputs have `description` and `type`; use `validation` blocks for constraints.
- Avoid hardcoded environment values: parameterize or use `tfvars` per environment (never commit secrets); use `sensitive = true` for secret outputs.
- Use `locals` for repeated expressions; tags applied consistently (owner, environment, task/project) via `default_tags` where supported.

## State and backends (MUST)

- Remote state backend with locking (S3 + DynamoDB, Azure Storage, GCS, Terraform Cloud); never commit `*.tfstate`, `*.tfplan`, or `.terraform/`.
- Separate state per environment/component to limit blast radius; use `terraform_remote_state` or explicit data sharing instead of one giant state.
- State files are encrypted at rest and access restricted; no secrets in plain state when avoidable (use secret manager references).

## Workflow (MUST)

1. `terraform fmt -recursive`
2. `terraform init -backend=false` / `terraform init`
3. `terraform validate`
4. `tflint`
5. `terraform plan -out=tfplan` — review every resource change; plans are mandatory in PRs for infrastructure changes.
6. Apply only via CI/CD or reviewed process; never `apply` unreviewed local plans against production.
7. No manual changes in the cloud console (drift); detect drift with scheduled plans.

- Prefer small, focused changes; separate state moves/refactors from functional changes when risky (`moved` blocks instead of destroy/create).
- Use `lifecycle { prevent_destroy = true }` for critical resources (databases, state buckets).
- Avoid `local-exec`/`remote-exec` provisioners; use user-data/config management/cloud-init instead.

## Modules and reuse (MUST)

- Module inputs validated; outputs minimal and documented; no provider configuration inside reusable modules (pass via `configuration_aliases` if needed).
- Pin external module sources to immutable tags/commits; no unpinned `ref=main`.
- Do not over-abstract one-resource modules; group resources that change together.

## Security (MUST)

- Least-privilege IAM policies/roles; no wildcard `Action: "*"` or `Resource: "*"` without explicit justification; use managed policies/conditions.
- Encryption enabled at rest and in transit (KMS/CMK where required); public access blocked by default for storage, databases, and buckets.
- Security groups/firewall rules narrow and documented; no `0.0.0.0/0` on administrative ports.
- Secrets generated/read from secret managers; mark sensitive and never output them in logs.
- Kubernetes provider/service accounts use workload identity/OIDC rather than static keys.

## Linting and tests

Copy `infrastructure/terraform/.tflint.hcl` to the project root and initialize plugins:

```hcl
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

rule "terraform_naming_convention" {
  enabled = true
  format  = "snake_case"
}

rule "terraform_documented_variables" {
  enabled = true
}

rule "terraform_documented_outputs" {
  enabled = true
}

rule "terraform_standard_module_structure" {
  enabled = true
}
```

- `tflint --recursive` in CI.
- Optional: `trivy config`, `checkov`, or `terraform-compliance` for policy as code on critical stacks.
- Testing: `terraform test` (1.6+) or Terratest for modules with non-trivial logic; validate plans in PR comments where possible.
- Document module usage and inputs/outputs in `README.md`.
