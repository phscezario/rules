# Personal Engineering Standards

My personal engineering playbook: principles, workflows, coding standards, linters, AI agent rules, and project bootstrap tooling. Any project, any stack, any AI.

> Playbook version: **1.0.0** · License: MIT

## Philosophy

- **Universal + Hybrid.** Quality, security, and consistency rules are **MUST** for every project. Architecture and framework choices are **SHOULD** and must be justified by a real problem.
- **Rules are executable.** Formatting and correctness are enforced by ESLint Stylistic, Prettier (non-JS), Stylelint, commitlint, .NET analyzers, and CI — not by memory.
- **Hybrid public repository.** The playbook is public; the `private/` folder and `standards.private/` in projects are gitignored for local/personal overrides.
- **AI-agnostic.** One set of rules, thin adapter files for Codex/AGENTS.md, OpenCode, Claude Code, Gemini, GitHub Copilot, and Cursor.

## Repository layout

```text
bootstrap-standards.*  Standalone bootstrap (fetch from GitHub + auto-detect stack)
governance/            Principles, workflows, task management (Jira/DDD/Fibonacci), architecture, quality
frontend/              JavaScript, TypeScript, React, Angular, Vue, shared tooling rules
backend/               .NET/C# and Node standards
infrastructure/        YAML, Docker, Kubernetes, Terraform, shell, CI/CD standards + linter configs
ai/                    AI engineering rules (core), domain rules, and tool adapters
tooling/
  packages/            npm-compatible config packages (@phscezario/*)
  dotnet/              NuGet package Phscezario.Engineering (globalconfig, props, Roslyn analyzer PHSE0001)
  templates/           Task, bug, feature spec, ADR, and PR templates
  gitignore/           Composable .gitignore fragments
  hooks/               lefthook.yml (pre-commit, commit-msg, pre-push)
  scripts/             init-project.ps1 and init-project.sh (import standards into a project)
private/               Personal overrides (gitignored)
```

## Quick start — bootstrap from GitHub

The bootstrap scripts fetch the playbook directly from GitHub (`https://github.com/phscezario/rules.git`, `main`), detect the project type automatically, and apply the standards. No local playbook checkout is required.

### Windows (PowerShell)

Place the script in the project folder (or download it there) and run it:

```powershell
Invoke-WebRequest https://raw.githubusercontent.com/phscezario/rules/main/bootstrap-standards.ps1 -OutFile bootstrap-standards.ps1
.\bootstrap-standards.ps1
```

For a double-click experience, download both `bootstrap-standards.bat` and `bootstrap-standards.ps1` into the project folder and run the `.bat`.

### Linux / macOS

```bash
curl -fsSL https://raw.githubusercontent.com/phscezario/rules/main/bootstrap-standards.sh -o bootstrap-standards.sh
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
| `-Ref` / `--ref` | Branch or tag to fetch (default `main`) |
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

- `docs/standards/` — copy of `governance/`, `ai/`, `tooling/templates/`, plus the stack standards selected.
- `AGENTS.md` (+ `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `.cursor/rules/standards.mdc` as selected; `.ia/README.md` when the `ia` fallback is selected; opencode and codex use `AGENTS.md` directly).
- `.standards.json` — playbook version, stacks, adapters, task tool.
- `eslint.config.js`, `.prettierignore`, `prettier.config.cjs`, `stylelint.config.mjs`, `commitlint.config.cjs` for JS/TS projects.
- `.editorconfig`, `Directory.Build.props`, `Directory.Packages.props` for .NET projects.
- `.yamllint`, `.shellcheckrc`, `.hadolint.yaml`, `.tflint.hcl`, `.github/actionlint.yaml`, `.markdownlint-cli2.yaml` as applicable.
- `.gitignore` with a managed block (`# >>> personal-engineering-standards >>>`) composed from OS/IDE basics, secrets, and stack fragments. Standards/configs/docs are versioned in the project; `standards.private/` stays ignored.

## Installing in a new project

The npm and NuGet packages are **not published yet**. Use the local packages/tarballs below until they are published; the generated configs work either way.

### 1. Generate docs and configs

Run `init-project` from this repository (see Quick start). It writes the standards snapshot, AI entry points, linter configs, and the managed `.gitignore` block into the project.

### 2. Install Node tooling (JS/TS projects)

Install from the local package folders (works on the same machine, follows source changes):

```powershell
$playbook = 'C:\path\to\rules'
npm install --save-dev eslint typescript prettier stylelint @commitlint/cli `
  "file:$playbook/tooling/packages/eslint-config" `
  "file:$playbook/tooling/packages/prettier-config" `
  "file:$playbook/tooling/packages/stylelint-config" `
  "file:$playbook/tooling/packages/commitlint-config"
```

```bash
# point PLAYBOOK at the playbook checkout (for example ../rules)
PLAYBOOK="../rules"
npm install --save-dev eslint typescript prettier stylelint @commitlint/cli \
  "file:$PLAYBOOK/tooling/packages/eslint-config" \
  "file:$PLAYBOOK/tooling/packages/prettier-config" \
  "file:$PLAYBOOK/tooling/packages/stylelint-config" \
  "file:$PLAYBOOK/tooling/packages/commitlint-config"
```

For a portable snapshot (recommended before sharing/CI), pack tarballs once:

```powershell
.\tooling\scripts\pack-local.ps1
```

```bash
./tooling/scripts/pack-local.sh
```

Then install the tarballs from `artifacts/npm/`:

```bash
npm install --save-dev eslint typescript prettier stylelint @commitlint/cli \
  ../Rules/artifacts/npm/phscezario-eslint-config-1.0.0.tgz \
  ../Rules/artifacts/npm/phscezario-prettier-config-1.0.0.tgz \
  ../Rules/artifacts/npm/phscezario-stylelint-config-1.0.0.tgz \
  ../Rules/artifacts/npm/phscezario-commitlint-config-1.0.0.tgz
```

After publishing to npm, replace the paths with the registry packages:

```bash
npm install --save-dev eslint typescript prettier stylelint @commitlint/cli \
  @phscezario/eslint-config @phscezario/prettier-config \
  @phscezario/stylelint-config @phscezario/commitlint-config
```

### 3. Install the .NET package

Pack once from this repository:

```bash
dotnet pack tooling/dotnet/Phscezario.Engineering/Phscezario.Engineering.csproj -c Release -o artifacts/nuget
```

Add a local source to the project (or to a `NuGet.config` at the repository root):

```xml
<configuration>
  <packageSources>
    <add key="phscezario-local" value="C:\path\to\rules\artifacts\nuget" />
  </packageSources>
</configuration>
```

```bash
dotnet add package Phscezario.Engineering --version 1.0.0
```

One-off alternative without a config file:

```bash
dotnet add package Phscezario.Engineering --version 1.0.0 --source C:\path\to\rules\artifacts\nuget
```

After publishing to NuGet.org: `dotnet add package Phscezario.Engineering`.

### 4. Finish setup

- Copy `tooling/hooks/lefthook.yml` and run `npx lefthook install` (see Git hooks).
- Add the quality scripts (`lint`, `format:check`, `test`, `build`, `quality`) to `package.json` as shown in `governance/quality/quality-gates.md`.
- Run the quality gate before the first commit.

## npm packages

Workspace packages under `tooling/packages/`, publishable to npm and compatible with npm/pnpm/yarn/bun:

| Package | Purpose |
|---|---|
| `@phscezario/eslint-config` | ESLint 9 flat config: `base`, `browser`, `node`, `typescript`, `react`, `vue`, `angular`; custom `phscezario/string-quotes` rule |
| `@phscezario/prettier-config` | Prettier for HTML, CSS, JSON, Markdown, YAML only (never JS/TS) |
| `@phscezario/stylelint-config` | Stylelint baseline for CSS/SCSS |
| `@phscezario/commitlint-config` | Conventional Commits rules (headers, types, scopes, line lengths) |

## NuGet package

`Phscezario.Engineering` (`tooling/dotnet/`):

- `buildTransitive/Phscezario.Engineering.props` enables `EnforceCodeStyleInBuild`, `AnalysisLevel latest-recommended`, and registers a global analyzer config.
- `content/engineering.globalconfig` sets `IDE0011` (mandatory braces) and `IDE0055` (formatting) to errors and nullable warnings to errors.
- Roslyn analyzer `PHSE0001`: expression-bodied members/lambdas (`=>`) must place the expression on the line after the arrow, with a code fix. Switch expression arms and block bodies are not affected.

```bash
dotnet add package Phscezario.Engineering
```

See `tooling/dotnet/README.md` for build, test, and publish commands.

## Standards index

### Governance

- Principles: `governance/principles/engineering-principles.md`, `clean-code.md`, `solid.md`, `security.md`, `performance.md`, `documentation.md`
- Workflows: `governance/workflows/git-flow.md`, `branching-strategy.md`, `commit-conventions.md`, `pull-requests.md`, `code-review.md`, `release-management.md`
- Task management: `governance/task-management/jira-task-standard.md`, `jira-task-example.md`
- Architecture: `governance/architecture/architecture-principles.md`, `domain-driven-design.md`, `adr-process.md`
- Quality: `governance/quality/quality-gates.md`, `testing-strategy.md`, `security-checklist.md`

### Frontend

- `frontend/javascript/javascript-standard.md`
- `frontend/typescript/typescript-standard.md`
- `frontend/react/react-standard.md`, `frontend/angular/angular-standard.md`, `frontend/vue/vue-standard.md`
- `frontend/shared/formatting-and-tooling.md`

### Backend

- `backend/dotnet/dotnet-standard.md`
- `backend/node/node-standard.md`

### Infrastructure

- `infrastructure/yaml/yaml-standard.md`
- `infrastructure/docker/docker-standard.md`
- `infrastructure/kubernetes/kubernetes-standard.md`
- `infrastructure/terraform/terraform-standard.md`
- `infrastructure/shell/shell-standard.md`
- `infrastructure/ci-cd/ci-cd-standard.md`

Config files live next to each standard (`.yamllint`, `hadolint.yaml`, `.tflint.hcl`, `.shellcheckrc`, `actionlint.yaml`).

### AI

- Entry points: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`, `.cursor/rules/standards.mdc`, and the `.ia/README.md` fallback when no AI tool is detected
- Core rules: `ai/core/` — principles, coding agent rules, code generation, code review, task execution, context management
- Domain rules: `ai/domains/` — frontend, backend, infrastructure
- Adapters: `ai/adapters/` — codex, opencode, claude, gemini, copilot, cursor, ia fallback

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

### Infrastructure

- 2-space indentation for YAML, JSON, CI, shell, and project config files unless the tool requires otherwise.

## Task, branch, and commit conventions

- Jira summary: `[<ProjectName>] - <Imperative, specific title>`.
- Jira description: DDD fields (Context/Bounded Context, Problem, Objective, Ubiquitous Language, Aggregates/Entities/VOs, Business Rules, Acceptance Criteria, Technical Considerations, Out of Scope, Dependencies & Risks, Definition of Done).
- Estimation: Fibonacci `1, 2, 3, 5, 8, 13, 21`; **8+ points must be split**. 8 is a hard ceiling allowed only as an approved, justified exception; `13+` is never accepted. Spikes are timeboxed and unestimated.
- Branch: `<prefix>/<KEY>-<short-kebab-title>`. Simple flow (small teams): `release/<KEY>-<short-title>` for every work branch; only `release/*` is treated as a release branch. Full Git Flow: `feat/`, `fix/`, `chore/`, `task/` for in-progress work and `release/<X.Y.Z>` for stabilization.
- Commit: mandatory prefix `feat:`, `fix:`, `chore:`, `version:`, or `breaking:` (extended: `docs:`, `style:`, `refactor:`, `perf:`, `test:`, `build:`, `ci:`, `revert:`) with a `Refs: <KEY>` trailer; commitlint enforced.
- PR title: `<type>(<scope>): <summary> (<KEY>)` — prefix first, same as commits (e.g. `feat(payments): prevent duplicate capture on retry (PAY-123)`); validated by commitlint.

## Git hooks

Copy `tooling/hooks/lefthook.yml` to the project root, then:

```bash
npm install --save-dev lefthook lefthook install
```

- `pre-commit`: ESLint `--fix` on staged JS/TS, Prettier `--write` on HTML/CSS/JSON/MD/YAML, `dotnet format --verify-no-changes` on staged C#.
- `commit-msg`: commitlint.
- `pre-push`: project quality command (`npm run quality`; adjust for .NET-only projects).

## Validate this repository

```bash
npm install
npm test
npm run lint:md
dotnet test tooling/dotnet/Phscezario.Engineering.Analyzers.Tests/Phscezario.Engineering.Analyzers.Tests.csproj
dotnet pack tooling/dotnet/Phscezario.Engineering/Phscezario.Engineering.csproj -c Release -o artifacts
```

CI (`.github/workflows/ci.yml`) runs the same Node and .NET checks plus `yamllint` and `actionlint`. `.github/workflows/pr-conventions.yml` validates PR titles with commitlint and checks branch prefixes.

## Publishing packages (when ready)

```bash
# npm packages (from repo root after login: npm login)
npm publish --workspace @phscezario/eslint-config --access public
npm publish --workspace @phscezario/prettier-config --access public
npm publish --workspace @phscezario/stylelint-config --access public
npm publish --workspace @phscezario/commitlint-config --access public

# NuGet package
dotnet pack tooling/dotnet/Phscezario.Engineering/Phscezario.Engineering.csproj -c Release -o artifacts
dotnet nuget push artifacts/Phscezario.Engineering.1.0.0.nupkg --source https://api.nuget.org/v3/index.json --api-key <NUGET_API_KEY>
```

## License

MIT — see `LICENSE`.
