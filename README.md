# Personal Engineering Standards

My personal engineering playbook: principles, workflows, coding standards, linters, AI agent rules, and project bootstrap tooling. Any project, any stack, any AI.

> Playbook version: **1.0.0** · License: MIT

## Philosophy

- **Universal + Hybrid.** Quality, security, and consistency rules are **MUST** for every project. Project structure is fixed (feature-based frontend, hexagonal backend with DDD); other architecture and framework choices are **SHOULD** and must be justified by a real problem.
- **Rules are executable.** Formatting and correctness are enforced by ESLint Stylistic, Prettier (non-JS), Stylelint, commitlint, .NET analyzers, and CI — not by memory.
- **Hybrid public repository.** The playbook is public; the `private/` folder and `standards.private/` in projects are gitignored for local/personal overrides.
- **AI-agnostic.** One set of rules, thin adapter files for Codex/AGENTS.md, OpenCode, Claude Code, Gemini, GitHub Copilot, and Cursor.

## Repository layout

The root holds only entry points, bootstrap scripts, and workspace metadata. Standards live under `standards/` and packages/configs/templates under `tooling/`.

```text
README.md, LICENSE, VERSION     Project overview, license, and playbook version
AGENTS.md, CLAUDE.md, GEMINI.md AI entry points (plus .cursor/ and .github/copilot-instructions.md)
bootstrap-standards.*           Standalone scripts: fetch from GitHub + auto-detect project stacks
standards/                      All standards (copied into projects under docs/standards/)
  governance/                   Principles, workflows, task management (Jira/DDD/Fibonacci), architecture, quality
  frontend/                     JavaScript, TypeScript, React, Angular, Vue, shared tooling rules
  backend/                      .NET/C# and Node standards
  infrastructure/               YAML, Docker, Kubernetes, Terraform, shell, CI/CD standards + linter configs
  ai/                           AI engineering rules (core), domain rules, and tool adapters
tooling/                        Packages, analyzer, templates, gitignore fragments, hooks, and scripts
  packages/                     npm config packages (@phscezario/*)
  dotnet/                       NuGet package Phscezario.Engineering + Roslyn analyzer PHSE0001
  templates/                    Task, bug, feature spec, ADR, and PR templates
  gitignore/                    Composable .gitignore fragments
  hooks/                        lefthook.yml (pre-commit, commit-msg, pre-push)
  scripts/                      init-project.ps1/.sh and pack-local.ps1/.sh
package.json, package-lock.json Node workspace metadata (packages under tooling/packages/)
private/                        Personal overrides (gitignored)
```

Detailed package installation, hooks, and publishing instructions live in [`tooling/README.md`](tooling/README.md).

## Quick start — bootstrap from GitHub

The bootstrap scripts fetch the playbook directly from GitHub (`https://github.com/phscezario/rules.git`, `master`), detect the project type automatically, and apply the standards. No local playbook checkout is required.

### Windows (PowerShell)

Place the script in the project folder (or download it there) and run it:

```powershell
Invoke-WebRequest https://raw.githubusercontent.com/phscezario/rules/master/bootstrap-standards.ps1 -OutFile bootstrap-standards.ps1
.\bootstrap-standards.ps1
```

For a double-click experience, download both `bootstrap-standards.bat` and `bootstrap-standards.ps1` into the project folder and run the `.bat`.

### Linux / macOS

```bash
curl -fsSL https://raw.githubusercontent.com/phscezario/rules/master/bootstrap-standards.sh -o bootstrap-standards.sh
bash bootstrap-standards.sh
```

### What the bootstrap detects

- **Stacks:** `dotnet` (`.sln`/`.slnx`/project files), Node/JS/TS (`package.json`, `tsconfig.json`, TypeScript files/dependency), `react`/`angular`/`vue` (dependencies/config files), `node` (server dependencies or non-browser Node project), `docker` (`Dockerfile`/Compose), `kubernetes` (`k8s/`, `helm/`, `Chart.yaml`, `kustomization.yaml`), `terraform` (`.tf`/`.tfvars`), `gh-actions` (`.github/workflows/*.yml`).
- **AI adapters:** existing `.opencode`/`opencode.json`/`opencode.jsonc` (`opencode`), `.claude`/`CLAUDE.md`, `.cursor`, `GEMINI.md`/`.gemini`, `.github/copilot-instructions.md`. If none is detected, it creates `.ia/README.md` with a hand-off note for your agent to incorporate `AGENTS.md` and `docs/standards/` later.
- **Fallback:** if no stack is detected, the script asks for a comma-separated list of stacks (or `none`). In non-interactive runs, pass `--stacks` / `-Stacks`.

| Option (PowerShell / bash) | Values |
|---|---|
| `-Path` / `--path` | Target project directory (default: current folder) |
| `-Name` / `--name` | Project name (default: folder name) |
| `-Stacks` / `--stacks` | Override detection; `dotnet,node,javascript,typescript,react,angular,vue,docker,kubernetes,terraform,gh-actions` or `none` |
| `-Ai` / `--ai` | Override detection; `codex,opencode,claude,copilot,cursor,gemini,ia` |
| `-TaskTool` / `--task-tool` | `jira,github,linear,azure` (default `jira`) |
| `-JiraKey` / `--jira-key` | Jira project key, e.g. `APP` |
| `-Repo` / `--repo` | Playbook git repository (default `https://github.com/phscezario/rules.git`) |
| `-Ref` / `--ref` | Branch or tag to fetch (default `master`) |
| `-PlaybookPath` / `--playbook-path` | Use a local checkout instead of fetching from GitHub |
| `-DryRun` / `--dry-run` | Show files without writing |
| `-Force` / `--force` | Overwrite generated files |
| `-KeepScript` / `--keep-script` | Keep the bootstrap script after a successful run |

By default the bootstrap script removes itself after a successful run (the `.bat` also removes itself and the sibling `.ps1`). It is kept on failure, on `-DryRun` / `--dry-run`, when `-KeepScript` / `--keep-script` is passed, or when running inside the playbook repository.

### Direct init from a checkout

If you already cloned the playbook next to the project:

```powershell
.\tooling\scripts\init-project.ps1 -Path ..\my-app -Name MyApp `
  -Stacks dotnet,angular,gh-actions -Ai codex,claude,copilot -TaskTool jira -JiraKey APP
```

```bash
./tooling/scripts/init-project.sh --path ../my-app --name MyApp \
  --stacks dotnet,angular,gh-actions --ai codex,claude,copilot --task-tool jira --jira-key APP
```

| Option (PowerShell / bash) | Values |
|---|---|
| `-Path` / `--path` | Target project directory (required) |
| `-Name` / `--name` | Project name (default: folder name) |
| `-Stacks` / `--stacks` | `dotnet,node,javascript,typescript,react,angular,vue,docker,kubernetes,terraform,gh-actions` |
| `-Ai` / `--ai` | `codex,opencode,claude,copilot,cursor,gemini,ia` (default `codex`) |
| `-TaskTool` / `--task-tool` | `jira,github,linear,azure` (default `jira`) |
| `-JiraKey` / `--jira-key` | Jira project key, e.g. `APP` |
| `-DryRun` / `--dry-run` | Show files without writing |
| `-Force` / `--force` | Overwrite generated files |

What it generates (self-contained snapshot — imported projects do not depend on the playbook at runtime):

- `docs/standards/` — copy of `standards/governance/`, `standards/ai/`, `tooling/templates/`, plus the stack standards selected from `standards/frontend/`, `standards/backend/`, and `standards/infrastructure/`.
- `AGENTS.md` (+ `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `.cursor/rules/standards.mdc` as selected; `.ia/README.md` when the `ia` fallback is selected; opencode and codex use `AGENTS.md` directly).
- `.standards.json` — playbook version, stacks, adapters, task tool.
- `eslint.config.js`, `.prettierignore`, `prettier.config.cjs`, `stylelint.config.mjs`, `commitlint.config.cjs` for JS/TS projects.
- `.editorconfig`, `Directory.Build.props`, `Directory.Packages.props` for .NET projects.
- `.yamllint`, `.shellcheckrc`, `.hadolint.yaml`, `.tflint.hcl`, `.github/actionlint.yaml`, `.markdownlint-cli2.yaml` as applicable.
- `.gitignore` with a managed block (`# >>> personal-engineering-standards >>>`) composed from OS/IDE basics, secrets, and stack fragments. Standards/configs/docs are versioned in the project; `standards.private/` stays ignored.

## Standards index

### [Governance](standards/governance/)

- Principles: [engineering-principles.md](standards/governance/principles/engineering-principles.md), [clean-code.md](standards/governance/principles/clean-code.md), [solid.md](standards/governance/principles/solid.md), [security.md](standards/governance/principles/security.md), [performance.md](standards/governance/principles/performance.md), [documentation.md](standards/governance/principles/documentation.md), [privacy.md](standards/governance/principles/privacy.md)
- Workflows: [git-flow.md](standards/governance/workflows/git-flow.md), [branching-strategy.md](standards/governance/workflows/branching-strategy.md), [commit-conventions.md](standards/governance/workflows/commit-conventions.md), [pull-requests.md](standards/governance/workflows/pull-requests.md), [code-review.md](standards/governance/workflows/code-review.md), [release-management.md](standards/governance/workflows/release-management.md), [local-development.md](standards/governance/workflows/local-development.md)
- Task management: [jira-task-standard.md](standards/governance/task-management/jira-task-standard.md), [jira-task-example.md](standards/governance/task-management/jira-task-example.md)
- Architecture: [architecture-principles.md](standards/governance/architecture/architecture-principles.md), [domain-driven-design.md](standards/governance/architecture/domain-driven-design.md), [api-design.md](standards/governance/architecture/api-design.md), [data-and-messaging.md](standards/governance/architecture/data-and-messaging.md), [adr-process.md](standards/governance/architecture/adr-process.md)
- Quality: [quality-gates.md](standards/governance/quality/quality-gates.md), [testing-strategy.md](standards/governance/quality/testing-strategy.md), [security-checklist.md](standards/governance/quality/security-checklist.md), [production-readiness.md](standards/governance/quality/production-readiness.md), [logging-standard.md](standards/governance/quality/logging-standard.md)

### [Frontend](standards/frontend/)

- [javascript-standard.md](standards/frontend/javascript/javascript-standard.md) · [typescript-standard.md](standards/frontend/typescript/typescript-standard.md)
- Frameworks: [react-standard.md](standards/frontend/react/react-standard.md), [angular-standard.md](standards/frontend/angular/angular-standard.md), [vue-standard.md](standards/frontend/vue/vue-standard.md)
- Shared: [feature-based-architecture.md](standards/frontend/shared/feature-based-architecture.md), [accessibility-and-i18n.md](standards/frontend/shared/accessibility-and-i18n.md), [formatting-and-tooling.md](standards/frontend/shared/formatting-and-tooling.md)

### [Backend](standards/backend/)

- [dotnet-standard.md](standards/backend/dotnet/dotnet-standard.md) · [node-standard.md](standards/backend/node/node-standard.md)

### [Infrastructure](standards/infrastructure/)

- [yaml-standard.md](standards/infrastructure/yaml/yaml-standard.md) · [docker-standard.md](standards/infrastructure/docker/docker-standard.md) · [kubernetes-standard.md](standards/infrastructure/kubernetes/kubernetes-standard.md) · [terraform-standard.md](standards/infrastructure/terraform/terraform-standard.md) · [shell-standard.md](standards/infrastructure/shell/shell-standard.md) · [ci-cd-standard.md](standards/infrastructure/ci-cd/ci-cd-standard.md)
- Linter configs live next to each standard (`.yamllint`, `hadolint.yaml`, `.tflint.hcl`, `.shellcheckrc`, `actionlint.yaml`).

### [AI](standards/ai/)

- Entry points at the root: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `.cursor/rules/standards.mdc`, and the `.ia/README.md` fallback when no AI tool is detected
- Agents never run state-changing git commands (commit, push, pull, merge, rebase, ...) without a direct order from the user; all code is reviewed before it enters git
- Core rules: `standards/ai/core/` — principles, coding agent rules, code generation, code review, task execution, context management
- Domain rules: `standards/ai/domains/` — frontend, backend, infrastructure
- Adapters: `standards/ai/adapters/` — codex, opencode, claude, gemini, copilot, cursor, ia fallback

## Tooling

Detailed instructions (installing packages in a new project, local tarballs, hooks, and publishing) are in [`tooling/README.md`](tooling/README.md).

- **npm config packages** (`tooling/packages/`): `@phscezario/eslint-config`, `@phscezario/prettier-config`, `@phscezario/stylelint-config`, `@phscezario/commitlint-config` — publishable and compatible with npm/pnpm/yarn/bun.
- **NuGet package** (`tooling/dotnet/`): `Phscezario.Engineering` with the mandatory-braces/formatting global config and the `PHSE0001` expression-body analyzer + code fix.
- **Scripts** (`tooling/scripts/`): `init-project.ps1/.sh` to import standards into a project; `pack-local.ps1/.sh` to build local npm tarballs and the NuGet package.
- **Templates** (`tooling/templates/`): Jira task/bug, general task, bug, feature specification, ADR, pull request, runbook, postmortem, and internal/external documentation templates.
- **Git hooks** (`tooling/hooks/lefthook.yml`): pre-commit formatting, commit-msg commitlint, pre-push quality gate.
- **Gitignore fragments** (`tooling/gitignore/`): `base`, `dotnet`, `infra`, `node`, `python`, and `secrets` fragments composed by `init-project`.

## Core formatting rules

### JavaScript / TypeScript (ESLint Stylistic; Prettier does not touch JS/TS)

- 2-space indentation, LF, semicolons always.
- Single quotes; backticks for strings containing apostrophes or interpolation; double quotes only in JSX/HTML attributes and JSON.
- Braces mandatory for every control flow and every arrow function body (`arrow-body-style: always`).
- Stroustrup: `if (condition) {` on the same line, `}` on its own line, `else` / `else if` / `catch` / `finally` on a new line — never `} else {`.
- Spaces inside single-line `{ }`; no spaces inside `[ ]` or `( )`; trailing commas in multiline lists.
- Prettier is allowed only for HTML, CSS, JSON, Markdown, and YAML (`.prettierignore` excludes JS/TS).

### C# / .NET

- 4-space indentation; Allman braces; braces mandatory for `if`/`else`/loops (`IDE0011` error).
- Functions use blocks, except expression-bodied (`=>`) single expressions with the expression on the line after `=>` (`PHSE0001`).
- Double-quoted strings.
- Nullable reference types enabled; warnings as errors.
- XML documentation (`///`) mandatory on every public type and member; endpoints (`Endpoints/`, named methods, no inline lambdas) and abstractions (`Abstractions/`) are always public, so they are always documented (`CS1591` error); test projects and migrations are exempt.

### Infrastructure

- 2-space indentation for YAML, JSON, CI, shell, and project config files unless the tool requires otherwise.

## Project structure

- **Frontend:** feature-based. `app/`, `features/<feature>/` (`pages/`, `components/`, `hooks/`, `api/`, `models/`, `index.ts`), `shared/`. Import other features only through their `index.ts`.
- **Backend:** hexagonal with DDD. `Api` (`Endpoints/`, `Models/`), `Application` (`Abstractions/`, `Services/`, `Models/`), `Domain` (`Entities/`, `ValueObjects/`, `Enums/`, `Rules/`), `Infrastructure` (`Persistence/`, `Clients/`, `Background/`), `Workers` (`Consumers/`, `Clients/`, `Endpoints/`, `Models/`). Dependencies point inward.
- Every file lives in the folder for its role, never loose at the root of a layer, module, or feature.
- Deviations require an ADR. Details: `standards/governance/architecture/`.

## Local development and environments

- **Docker:** infrastructure only (database, broker, cache, identity provider). Run applications natively; never start them with Docker locally.
- **Web:** `npm run dev` (local), `npm run staging` (runs locally, points to staging), `build:staging`, `build:production`; `build` is an alias of `build:production`.
- **.NET:** `appsettings.Development.json` and `appsettings.Staging.json`, switched with `dotnet run --launch-profile dev` or `dotnet run --launch-profile staging`.
- **Migrations:** applied automatically in local development and hosted staging; explicit pipeline step in production.
- Never point a local run to production; never run migrations or seeds against staging from a local machine.
- Details: `standards/governance/workflows/local-development.md`.

## Task, branch, and commit conventions

- Jira summary: `[<ProjectName>] - <Imperative, specific title>`.
- Jira description: DDD fields (Context/Bounded Context, Problem, Objective, Ubiquitous Language, Aggregates/Entities/VOs, Business Rules, Acceptance Criteria, Technical Considerations, Out of Scope, Dependencies & Risks, Definition of Done).
- Estimation: Fibonacci `1, 2, 3, 5, 8, 13, 21`; **8+ points must be split**. 8 is a hard ceiling allowed only as an approved, justified exception; `13+` is never accepted. Spikes are timeboxed and unestimated.
- Main branch: always `master`, never `main`. Create new repositories with `git init -b master`.
- Branch: `<prefix>/<KEY>-<short-kebab-title>`. Simple flow (small teams): `release/<KEY>-<short-title>` for every work branch; only `release/*` is treated as a release branch. Full Git Flow: `feat/`, `fix/`, `chore/`, `task/` for in-progress work and `release/<X.Y.Z>` for stabilization.
- Commit: mandatory prefix `feat:`, `fix:`, `chore:`, `version:`, or `breaking:` (extended: `docs:`, `style:`, `refactor:`, `perf:`, `test:`, `build:`, `ci:`, `revert:`) with a `Refs: <KEY>` trailer; commitlint enforced.
- PR title: `<type>(<scope>): <summary> (<KEY>)` — prefix first, same as commits (e.g. `feat(payments): prevent duplicate capture on retry (PAY-123)`); validated by commitlint.

## Validate this repository

```bash
npm install
npm test
npm run lint:md
dotnet test tooling/dotnet/Phscezario.Engineering.Analyzers.Tests/Phscezario.Engineering.Analyzers.Tests.csproj
dotnet pack tooling/dotnet/Phscezario.Engineering/Phscezario.Engineering.csproj -c Release -o artifacts
```

CI (`.github/workflows/ci.yml`) runs the same Node and .NET checks plus `yamllint` and `actionlint`. `.github/workflows/pr-conventions.yml` validates PR titles with commitlint and checks branch prefixes.

## License

MIT — see [`LICENSE`](LICENSE).
