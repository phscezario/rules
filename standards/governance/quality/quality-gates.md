# Quality Gates

A quality gate is an automated check that must pass before code is merged. Gates are enforced locally (scripts + git hooks) and in CI; they are never bypassed with `--no-verify` or silenced warnings.

## The standard gate

| Step | JavaScript / TypeScript | .NET | Infrastructure |
|---|---|---|---|
| Format check | ESLint Stylistic (`eslint .`) — Prettier does **not** format JS/TS | `dotnet format --verify-no-changes` | `yamllint`, `terraform fmt -check`, `shfmt -d` (optional) |
| Lint | `eslint .` (types + framework rules) | Analyzers `IDE0011`, `IDE0055`, `PHSE0001`, `CA*` recommended | `actionlint`, `hadolint`, `tflint`, `shellcheck` |
| Build | `npm run build` / `tsc --noEmit` | `dotnet build` (warnings as errors) | `kubeconform`, `terraform validate` |
| Tests | `npm test` | `dotnet test` | Policy/unit tests where applicable |
| Security | `npm audit` / dependency review | `dotnet list package --vulnerable` | secret scanning, pinned images/actions |

CSS/HTML/JSON/Markdown/YAML formatting: Prettier (`prettier --check .`), with JS/TS excluded via `.prettierignore`. Markdown lint: `markdownlint-cli2`.

## Local workflow

- **Pre-commit:** ESLint `--fix` on staged JS/TS, Prettier `--write` on HTML/CSS/JSON/MD/YAML, `dotnet format --verify-no-changes` on staged C# (see `tooling/hooks/lefthook.yml`).
- **Commit message:** commitlint enforces Conventional Commits.
- **Pre-push / manual:** the project's full quality command (e.g., `npm run quality`).
- **CI:** identical commands to local; CI is the authoritative gate.

## Package scripts convention (Node projects)

```json
{
  "scripts": {
    "lint": "eslint .",
    "format": "prettier --write .",
    "format:check": "prettier --check .",
    "test": "vitest run",
    "build": "npm run build:production",
    "build:staging": "tsc --noEmit && vite build --mode staging",
    "build:production": "tsc --noEmit && vite build --mode production",
    "quality": "npm run lint && npm run format:check && npm run test && npm run build"
  }
}
```

Web projects also expose `dev` and `staging`; see `governance/workflows/local-development.md`.

## Rules

- CI must fail on lint errors, test failures, build failures, and formatting violations in files the tooling covers.
- Warnings are treated as errors in new code (`TreatWarningsAsErrors`, TypeScript strict, no implicit `any`).
- Suppressing a rule requires a comment with justification, limited to the narrowest scope, and reviewer approval. Prefer fixing the root cause.
- Do not weaken or delete tests or lint rules to make a pipeline pass.
- Dependencies with known critical vulnerabilities block release until upgraded or explicitly accepted with an owner and expiry.
- Gate failures are fixed in the same PR; never merge red.

## What is not automated (still required)

- Acceptance criteria verified against the task (with evidence in the PR).
- Code review by another person, covering correctness, security, and design.
- Internal and external documentation, plus ADR updates when behavior or architecture changes.
