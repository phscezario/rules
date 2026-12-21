# Tooling

Packages, analyzers, templates, hooks, and scripts that make the standards executable. See the [root README](../README.md) for the playbook overview and bootstrap usage.

```text
tooling/
  packages/    npm config packages (@phscezario/*)
  dotnet/      NuGet package Phscezario.Engineering + Roslyn analyzer PHSE0001
  templates/   Task, bug, feature spec, ADR, and PR templates
  gitignore/   Composable .gitignore fragments
  hooks/       lefthook.yml (pre-commit, commit-msg, pre-push)
  scripts/     init-project.ps1/.sh and pack-local.ps1/.sh
```

## npm packages

Workspace packages under `tooling/packages/`, publishable to npm and compatible with npm/pnpm/yarn/bun:

| Package | Purpose |
|---|---|
| `@phscezario/eslint-config` | ESLint 9 flat config: `base`, `browser`, `node`, `typescript`, `react`, `vue`, `angular`; custom `phscezario/string-quotes` rule |
| `@phscezario/prettier-config` | Prettier for HTML, CSS, JSON, Markdown, YAML only (never JS/TS) |
| `@phscezario/stylelint-config` | Stylelint baseline for CSS/SCSS |
| `@phscezario/commitlint-config` | Conventional Commits rules (headers, types, scopes, line lengths) |

### Install in a JS/TS project

The packages are **not published yet**. Install from the local package folders (works on the same machine and follows source changes):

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

For a portable snapshot (recommended before sharing or CI), pack tarballs once:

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

## .NET package

`Phscezario.Engineering` (`tooling/dotnet/`):

- `buildTransitive/Phscezario.Engineering.props` enables `EnforceCodeStyleInBuild`, `AnalysisLevel latest-recommended`, and registers a global analyzer config.
- `content/engineering.globalconfig` sets `IDE0011` (mandatory braces) and `IDE0055` (formatting) to errors, nullable warnings to errors, and missing XML documentation on public members (`CS1591`) to errors. The `buildTransitive` props generate the documentation file except in projects whose name ends with `Tests`.
- Roslyn analyzer `PHSE0001`: expression-bodied members/lambdas (`=>`) must place the expression on the line after the arrow, with a code fix. Switch expression arms and block bodies are not affected.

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

After publishing to NuGet.org: `dotnet add package Phscezario.Engineering`. See [`tooling/dotnet/README.md`](dotnet/README.md) for build, test, and publish details.

## Git hooks

Copy `tooling/hooks/lefthook.yml` to the project root, then:

```bash
npm install --save-dev lefthook lefthook install
```

- `pre-commit`: ESLint `--fix` on staged JS/TS, Prettier `--write` on HTML/CSS/JSON/MD/YAML, `dotnet format --verify-no-changes` on staged C#.
- `commit-msg`: commitlint.
- `pre-push`: project quality command (`npm run quality`; adjust for .NET-only projects).

## Scripts

- `tooling/scripts/init-project.ps1` / `init-project.sh` — import the standards snapshot, linter configs, AI entry points, and managed `.gitignore` block into a project. Usually invoked by the standalone `bootstrap-standards.*` scripts at the repository root.
- `tooling/scripts/pack-local.ps1` / `pack-local.sh` — build local npm tarballs under `artifacts/npm/` and pack the NuGet package under `artifacts/nuget/`.

## Publishing packages (when ready)

```bash
# npm packages (from repo root after login: npm login)
npm publish --workspace @phscezario/eslint-config --access public
npm publish --workspace @phscezario/prettier-config --access public
npm publish --workspace @phscezario/stylelint-config --access public
npm publish --workspace @phscezario/commitlint-config --access public

# NuGet package
dotnet pack tooling/dotnet/Phscezario.Engineering/Phscezario.Engineering.csproj -c Release -o artifacts
dotnet nuget push artifacts/Phscezario.Engineering.1.1.0.nupkg --source https://api.nuget.org/v3/index.json --api-key <NUGET_API_KEY>
```
