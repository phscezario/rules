# AI Domain Rules — Infrastructure

Applies to YAML, GitHub Actions, Docker, Kubernetes, Terraform, and shell scripts.

## Must

- 2-space indentation for YAML/JSON/shell; LF line endings.
- Pin image tags and versions; never use `latest` in production manifests.
- Never embed secrets or tokens; use secret managers, OIDC, or environment injection.
- Apply least privilege to IAM roles, service accounts, and CI permissions (`permissions:` minimal in workflows).
- Validate before proposing: `yamllint`, `actionlint`, `kubeconform`, `hadolint`, `tflint`, `terraform fmt -check`, `shellcheck` as applicable.
- Terraform: remote state with locking; plan before apply; no manual drift.
- Containers: multi-stage builds, non-root user, minimal base image, healthchecks.
- Kubernetes: resource requests/limits, liveness/readiness probes, non-root security context.
- Pin third-party GitHub Actions by commit SHA for security-critical workflows.

## Must not

- Run or add our applications in local Docker Compose; it is for infrastructure only.
- Use `curl | bash` installs in Dockerfiles or CI without pinned versions/verification.
- Use `:latest` tags, mutable remote modules, or unpinned provider versions.
- Grant broad permissions (`write-all`, `*` IAM actions) without justification.
- Store state files or credentials in git.
