# CI/CD Standard

## Pipeline stages (default order)

1. **Validate:** format check, lint, schema/manifest validation (`yamllint`, `actionlint`, `hadolint`, `tflint`, `shellcheck`, `kubeconform`, `dotnet format --verify-no-changes`, `eslint .`, `prettier --check .`).
2. **Build:** compile/package with lockfiles (`npm ci`, `dotnet restore --locked-mode` where applicable); build once.
3. **Test:** unit + integration tests with coverage report; fail on failures.
4. **Security:** dependency audit, secret scanning, container image scan, IaC scan.
5. **Package/Publish:** artifacts/images tagged with SemVer + commit SHA; sign/SBOM where supported.
6. **Deploy:** promote the same artifact through environments; approvals for production; verify with smoke checks/health.

Fail fast: run fast checks first; parallelize independent jobs; cache dependencies (with lockfile key) but never cache secrets or build artifacts across trust boundaries.

## Workflow rules (MUST)

- **Minimal permissions:** set top-level `permissions: contents: read` and grant per-job permissions only as needed (`id-token: write` for OIDC, `packages: write` for publishing). Never `write-all`.
- **Pin third-party actions** to a full commit SHA for security-critical workflows (deploy, release, OIDC, publishing) with a comment of the version; well-known first-party actions may use major version tags for non-critical jobs. Prefer first-party actions.
- **Use OIDC** for cloud authentication; no long-lived cloud keys in secrets.
- **No secrets in logs:** never echo secrets; use masked env vars; avoid `set -x` in steps handling secrets.
- **Untrusted input:** never interpolate `${{ github.event.* }}` directly into `run:` scripts; pass through environment variables or use actions with typed inputs (prevents script injection).
- **Pin tool versions** (Node, .NET, Python, linters) explicitly (`actions/setup-node` with version, `global.json`, `mise`/`asdf` config) rather than relying on runner defaults.
- **Reproducible installs:** `npm ci` with committed lockfile; frozen pnpm lockfile; no `npm install` in CI.
- **Required checks** on protected branches mirror the quality gate; branch protection requires them.
- **Deploy jobs** depend on build+test+security; use environments with protection rules/approvals for production; concurrency group to prevent overlapping deploys.
- **Artifacts immutable:** build once, deploy the same artifact everywhere; tag images with version + digest. Exception: static web apps embed configuration at build time, so `build:staging` and `build:production` produce one artifact each, from the same commit and lockfile.
- **Timeouts and concurrency:** set `timeout-minutes` on jobs; `concurrency` groups to cancel superseded PR runs.
- **No `continue-on-error` on quality gates.** Upload reports (test results, coverage) on failure for diagnosis.
- **Self-hosted runners:** never on public repositories (untrusted PR code); isolate and label runners (configure labels in `actionlint.yaml`).

## GitHub Actions specifics

- Workflows in `.github/workflows/*.yml`; 2-space YAML; one workflow per concern (`ci.yml`, `release.yml`, `deploy.yml`, `security.yml`).
- Use `on:` with explicit events; restrict `pull_request` targets; avoid `pull_request_target` with checkout of PR code.
- Job names clear (`lint`, `test`, `build`, `security`); matrix for versions/OS with `fail-fast: false` only when all results are needed.
- Environment values via `env:` at workflow/job/step level, not inline duplicates.
- `actionlint` validates workflows; optional `zizmor`/`action-validator` for security analysis.

Example minimal CI:

```yaml
name: ci

on:
  push:
    branches: [master, develop]
  pull_request:

permissions:
  contents: read

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

jobs:
  quality:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run quality
```

## Branch protection alignment

CI/CD enforces the same commands as the local quality gate (`governance/quality/quality-gates.md`). If a check exists locally, it must exist in CI; if it is in CI, contributors must be able to run it locally.

## Pipeline hygiene

- Keep total PR pipeline under ~10 minutes; split slow suites and cache toolchains/lockfile-based dependencies.
- Avoid skipped/cancelled required checks on required workflows; use `if:` conditions carefully for path filters (`paths-ignore` for docs-only changes, but keep required status checks consistent).
- Document environment setup, secrets, and release process in `docs/runbooks/`.
- Pin container images used by jobs (`container: image:tag@sha256:...`).
