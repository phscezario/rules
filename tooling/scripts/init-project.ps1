#requires -Version 5.1
<#
.SYNOPSIS
    Imports the Personal Engineering Standards into a project (self-contained snapshot).

.DESCRIPTION
    Copies governance, AI, task and stack documentation into docs/standards/,
    generates linter/analyzer configuration files, composes .gitignore from
    fragments, creates AI entry points (AGENTS.md, CLAUDE.md, GEMINI.md,
    Copilot, Cursor) and writes a .standards.json manifest with the version.

.EXAMPLE
    .\init-project.ps1 -Path ..\my-app -Name MyApp -Stacks dotnet,angular -Ai codex,claude,copilot -TaskTool jira -JiraKey APP

.EXAMPLE
    .\init-project.ps1 -Path . -Stacks typescript,react -Ai claude,cursor -DryRun
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Path,

    [string]$Name,

    [string[]]$Stacks = @(),

    [string[]]$Ai = @('codex'),

    [ValidateSet('jira', 'github', 'linear', 'azure')]
    [string]$TaskTool = 'jira',

    [string]$JiraKey,

    [switch]$DryRun,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$validStacks = @('dotnet', 'node', 'javascript', 'typescript', 'react', 'angular', 'vue', 'docker', 'kubernetes', 'terraform', 'gh-actions')
$validAi = @('codex', 'opencode', 'claude', 'copilot', 'cursor', 'gemini', 'ia')

foreach ($stack in $Stacks) {
    if ($validStacks -notcontains $stack) {
        throw "Unknown stack '$stack'. Valid stacks: $($validStacks -join ', ')"
    }
}

foreach ($agent in $Ai) {
    if ($validAi -notcontains $agent) {
        throw "Unknown AI adapter '$agent'. Valid adapters: $($validAi -join ', ')"
    }
}

$playbookRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$version = ([System.IO.File]::ReadAllText((Join-Path $playbookRoot 'VERSION'))).Trim()

if ([System.IO.Path]::IsPathRooted($Path)) {
    $targetPath = [System.IO.Path]::GetFullPath($Path)
}
else {
    $targetPath = [System.IO.Path]::GetFullPath((Join-Path (Get-Location).Path $Path))
}

$projectName = $Name
if ([string]::IsNullOrWhiteSpace($projectName)) {
    $projectName = Split-Path -Leaf $targetPath
}
if ([string]::IsNullOrWhiteSpace($projectName)) {
    $projectName = 'Project'
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-Utf8File {
    param(
        [Parameter(Mandatory = $true)][string]$FullPath,
        [Parameter(Mandatory = $true)][string]$Content
    )

    $parent = Split-Path -Parent $FullPath
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    [System.IO.File]::WriteAllText($FullPath, $Content, $utf8NoBom)
}

function Write-ProjectFile {
    param(
        [Parameter(Mandatory = $true)][string]$RelativePath,
        [Parameter(Mandatory = $true)][string]$Content,
        [switch]$Overwrite
    )

    $fullPath = Join-Path $targetPath $RelativePath

    if ((Test-Path -LiteralPath $fullPath) -and -not $Force -and -not $Overwrite) {
        Write-Host "  skip     $RelativePath (already exists)"
        return
    }

    if ($DryRun) {
        Write-Host "  dry-run  $RelativePath"
        return
    }

    Write-Utf8File -FullPath $fullPath -Content $Content
    Write-Host "  write    $RelativePath"
}

function Copy-ProjectTextFile {
    param(
        [Parameter(Mandatory = $true)][string]$SourceRelative,
        [Parameter(Mandatory = $true)][string]$DestinationRelative
    )

    $source = Join-Path $playbookRoot $SourceRelative
    if (-not (Test-Path -LiteralPath $source)) {
        Write-Warning "Playbook file not found: $SourceRelative"
        return
    }

    $content = [System.IO.File]::ReadAllText($source)
    Write-ProjectFile -RelativePath $DestinationRelative -Content $content
}

function Copy-ProjectDirectory {
    param(
        [Parameter(Mandatory = $true)][string]$SourceRelative,
        [Parameter(Mandatory = $true)][string]$DestinationRelative
    )

    $sourceDir = Join-Path $playbookRoot $SourceRelative
    if (-not (Test-Path -LiteralPath $sourceDir)) {
        return
    }

    $sourceDirWithSeparator = $sourceDir.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
    $files = Get-ChildItem -LiteralPath $sourceDir -File -Recurse | Sort-Object FullName

    foreach ($file in $files) {
        $relative = $file.FullName.Substring($sourceDirWithSeparator.Length) -replace '\\', '/'
        $dest = $DestinationRelative.TrimEnd('/') + '/' + $relative
        $sourceRel = $SourceRelative.TrimEnd('/') + '/' + $relative
        Copy-ProjectTextFile -SourceRelative $sourceRel -DestinationRelative $dest
    }
}

function Test-AnyStack {
    param([string[]]$Candidates, [string[]]$Selected)

    foreach ($item in $Candidates) {
        if ($Selected -contains $item) {
            return $true
        }
    }

    return $false
}

$frontendStacks = @('javascript', 'typescript', 'react', 'angular', 'vue')
$jsStacks = @('javascript', 'typescript', 'react', 'angular', 'vue', 'node')
$infraStacks = @('docker', 'kubernetes', 'terraform', 'gh-actions')

$hasFrontend = Test-AnyStack -Candidates $frontendStacks -Selected $Stacks
$hasJs = Test-AnyStack -Candidates $jsStacks -Selected $Stacks
$hasTypeScript = Test-AnyStack -Candidates @('typescript', 'react', 'angular', 'vue') -Selected $Stacks
$hasInfra = Test-AnyStack -Candidates $infraStacks -Selected $Stacks

Write-Host "Personal Engineering Standards v$version -> $targetPath"
Write-Host "Project: $projectName | Stacks: $(if ($Stacks.Count -gt 0) { $Stacks -join ', ' } else { 'none' }) | AI: $($Ai -join ', ')"

# ---------------------------------------------------------------------------
# 1. Documentation snapshot
# ---------------------------------------------------------------------------
Write-Host "`nDocumentation snapshot:"

Copy-ProjectDirectory -SourceRelative 'standards/governance' -DestinationRelative 'docs/standards/governance'
Copy-ProjectDirectory -SourceRelative 'standards/ai' -DestinationRelative 'docs/standards/ai'
Copy-ProjectDirectory -SourceRelative 'tooling/templates' -DestinationRelative 'docs/standards/templates'

$docDirs = New-Object System.Collections.Generic.List[string]
function Add-DocDir {
    param([string]$Dir)

    if (-not $docDirs.Contains($Dir)) {
        $docDirs.Add($Dir)
    }
}

if ($Stacks -contains 'javascript') {
    Add-DocDir 'frontend/javascript'
}

if ($Stacks -contains 'typescript') {
    Add-DocDir 'frontend/typescript'
    Add-DocDir 'frontend/javascript'
}

foreach ($framework in @('react', 'angular', 'vue')) {
    if ($Stacks -contains $framework) {
        Add-DocDir "frontend/$framework"
        Add-DocDir 'frontend/typescript'
        Add-DocDir 'frontend/javascript'
    }
}

if ($hasFrontend) {
    Add-DocDir 'frontend/shared'
}

if ($Stacks -contains 'node') {
    Add-DocDir 'backend/node'
}

if ($Stacks -contains 'dotnet') {
    Add-DocDir 'backend/dotnet'
}

if ($Stacks -contains 'docker') {
    Add-DocDir 'infrastructure/docker'
}

if ($Stacks -contains 'kubernetes') {
    Add-DocDir 'infrastructure/yaml'
    Add-DocDir 'infrastructure/kubernetes'
}

if ($Stacks -contains 'terraform') {
    Add-DocDir 'infrastructure/terraform'
    Add-DocDir 'infrastructure/shell'
}

if ($Stacks -contains 'gh-actions') {
    Add-DocDir 'infrastructure/ci-cd'
    Add-DocDir 'infrastructure/yaml'
    Add-DocDir 'infrastructure/shell'
}

foreach ($dir in $docDirs) {
    Copy-ProjectDirectory -SourceRelative ('standards/' + $dir) -DestinationRelative ('docs/standards/' + $dir)
}

# ---------------------------------------------------------------------------
# 2. JavaScript / TypeScript tooling
# ---------------------------------------------------------------------------
if ($hasJs) {
    Write-Host "`nJavaScript / TypeScript configs:"

    $eslintImports = New-Object System.Collections.Generic.List[string]
    $eslintConfigs = New-Object System.Collections.Generic.List[string]

    $eslintImports.Add("import base from '@phscezario/eslint-config/base';")
    $eslintConfigs.Add('...base')

    if ($hasTypeScript) {
        $eslintImports.Add("import typescript from '@phscezario/eslint-config/typescript';")
        $eslintConfigs.Add('...typescript')
    }

    if ($Stacks -contains 'react') {
        $eslintImports.Add("import react from '@phscezario/eslint-config/react';")
        $eslintConfigs.Add('...react')
    }

    if ($Stacks -contains 'vue') {
        $eslintImports.Add("import vue from '@phscezario/eslint-config/vue';")
        $eslintConfigs.Add('...vue')
    }

    if ($Stacks -contains 'angular') {
        $eslintImports.Add("import angular from '@phscezario/eslint-config/angular';")
        $eslintConfigs.Add('...angular')
    }

    $plainBrowser = ($Stacks -contains 'javascript') -and -not (Test-AnyStack -Candidates @('react', 'vue', 'angular') -Selected $Stacks)
    if ($plainBrowser) {
        $eslintImports.Add("import browser from '@phscezario/eslint-config/browser';")
        $eslintConfigs.Add('...browser')
    }

    if ($Stacks -contains 'node') {
        $eslintImports.Add("import node from '@phscezario/eslint-config/node';")
        $eslintConfigs.Add('...node')
    }

    $eslintContent = "// Generated by Personal Engineering Standards v$version`n"
    $eslintContent += "// Install: npm install --save-dev eslint @phscezario/eslint-config`n"
    if ($hasTypeScript) {
        $eslintContent += "// TypeScript projects also need: npm install --save-dev typescript`n"
    }
    $eslintContent += ($eslintImports -join "`n") + "`n`nexport default [" + ($eslintConfigs -join ', ') + "];`n"

    Write-ProjectFile -RelativePath 'eslint.config.js' -Content $eslintContent

    $prettierIgnore = @'
# JS/TS is formatted by ESLint Stylistic (@phscezario/eslint-config)
*.js
*.jsx
*.mjs
*.cjs
*.ts
*.tsx
*.mts
*.cts

# Dependencies and build output
node_modules/
dist/
build/
coverage/
.angular/
.next/
.nuxt/
'@

    Write-ProjectFile -RelativePath '.prettierignore' -Content ($prettierIgnore + "`n")

    if ($hasFrontend) {
        $prettierConfig = "module.exports = require('@phscezario/prettier-config');`n"
        Write-ProjectFile -RelativePath 'prettier.config.cjs' -Content $prettierConfig

        $stylelintConfig = "export default {`n  extends: ['@phscezario/stylelint-config'],`n};`n"
        Write-ProjectFile -RelativePath 'stylelint.config.mjs' -Content $stylelintConfig
    }

    $commitlintConfig = "module.exports = {`n  extends: ['@phscezario/commitlint-config'],`n};`n"
    Write-ProjectFile -RelativePath 'commitlint.config.cjs' -Content $commitlintConfig
}

# ---------------------------------------------------------------------------
# 3. .NET configs
# ---------------------------------------------------------------------------
if ($Stacks -contains 'dotnet') {
    Write-Host "`n.NET configs:"

    Copy-ProjectTextFile -SourceRelative 'tooling/dotnet/templates/.editorconfig' -DestinationRelative '.editorconfig'
    Copy-ProjectTextFile -SourceRelative 'tooling/dotnet/templates/Directory.Build.props' -DestinationRelative 'Directory.Build.props'
    Copy-ProjectTextFile -SourceRelative 'tooling/dotnet/templates/Directory.Packages.props' -DestinationRelative 'Directory.Packages.props'
}

# ---------------------------------------------------------------------------
# 4. Infrastructure configs
# ---------------------------------------------------------------------------
if ($hasInfra) {
    Write-Host "`nInfrastructure configs:"

    Copy-ProjectTextFile -SourceRelative 'standards/infrastructure/yaml/.yamllint' -DestinationRelative '.yamllint'
    Copy-ProjectTextFile -SourceRelative 'standards/infrastructure/shell/.shellcheckrc' -DestinationRelative '.shellcheckrc'
}

if ($Stacks -contains 'docker') {
    Copy-ProjectTextFile -SourceRelative 'standards/infrastructure/docker/hadolint.yaml' -DestinationRelative '.hadolint.yaml'
}

if ($Stacks -contains 'terraform') {
    Copy-ProjectTextFile -SourceRelative 'standards/infrastructure/terraform/.tflint.hcl' -DestinationRelative '.tflint.hcl'
}

if ($Stacks -contains 'gh-actions') {
    Copy-ProjectTextFile -SourceRelative 'standards/infrastructure/ci-cd/actionlint.yaml' -DestinationRelative '.github/actionlint.yaml'
}

Copy-ProjectTextFile -SourceRelative '.markdownlint-cli2.yaml' -DestinationRelative '.markdownlint-cli2.yaml'

# commitlint for non-JS projects too
if (-not $hasJs) {
    $commitlintConfig = "module.exports = {`n  extends: ['@phscezario/commitlint-config'],`n};`n"
    Write-ProjectFile -RelativePath 'commitlint.config.cjs' -Content $commitlintConfig
}

# ---------------------------------------------------------------------------
# 5. .gitignore (managed block)
# ---------------------------------------------------------------------------
Write-Host "`n.gitignore:"

$fragments = New-Object System.Collections.Generic.List[string]
$fragments.Add('base.gitignore')
$fragments.Add('secrets.gitignore')

if ($hasJs) {
    $fragments.Add('node.gitignore')
}

if ($Stacks -contains 'dotnet') {
    $fragments.Add('dotnet.gitignore')
}

if (Test-AnyStack -Candidates @('docker', 'kubernetes', 'terraform') -Selected $Stacks) {
    $fragments.Add('infra.gitignore')
}

$blockParts = New-Object System.Collections.Generic.List[string]
$blockParts.Add('# >>> personal-engineering-standards >>>')

foreach ($fragment in $fragments) {
    $fragmentPath = Join-Path $playbookRoot ('tooling/gitignore/' + $fragment)
    if (Test-Path -LiteralPath $fragmentPath) {
        $blockParts.Add(([System.IO.File]::ReadAllText($fragmentPath)).TrimEnd())
    }
}

$blockParts.Add('# <<< personal-engineering-standards <<<')
$managedBlock = ($blockParts -join "`n`n") + "`n"

$gitignoreFullPath = Join-Path $targetPath '.gitignore'
$gitignoreContent = $managedBlock

if ((Test-Path -LiteralPath $gitignoreFullPath) -and -not $Force) {
    $existing = [System.IO.File]::ReadAllText($gitignoreFullPath)
    $pattern = '(?s)# >>> personal-engineering-standards >>>.*?# <<< personal-engineering-standards <<<\r?\n?'

    if ([regex]::IsMatch($existing, $pattern)) {
        $gitignoreContent = [regex]::Replace($existing, $pattern, $managedBlock)
    }
    elseif ([string]::IsNullOrWhiteSpace($existing)) {
        $gitignoreContent = $managedBlock
    }
    else {
        $gitignoreContent = $existing.TrimEnd() + "`n`n" + $managedBlock
    }
}

if ($DryRun) {
    Write-Host '  dry-run  .gitignore'
}
else {
    Write-Utf8File -FullPath $gitignoreFullPath -Content $gitignoreContent
    Write-Host '  write    .gitignore (managed block)'
}

# ---------------------------------------------------------------------------
# 6. AI entry points
# ---------------------------------------------------------------------------
Write-Host "`nAI entry points:"

$stacksLabel = 'unspecified'
if ($Stacks.Count -gt 0) {
    $stacksLabel = $Stacks -join ', '
}

$taskLine = $TaskTool
if (-not [string]::IsNullOrWhiteSpace($JiraKey)) {
    $taskLine = "$TaskTool (project key: $JiraKey)"
}

$agentsTemplate = @'
# Engineering Instructions

This project follows the **Personal Engineering Standards** playbook (v{{VERSION}}).

- **Project:** {{NAME}}
- **Stacks:** {{STACKS}}
- **Task tool:** {{TASK_TOOL}}

## Read before implementing

1. This file and `ai/core/` + `ai/domains/` inside `docs/standards/`.
2. The stack standards under `docs/standards/` relevant to the task.
3. The task description and its acceptance criteria (see `docs/standards/governance/task-management/`).
4. `standards.private/` (if present) for local/personal overrides.
5. Existing code, tests, and architecture docs (`docs/architecture/`, ADRs).

## Mandatory principles

1. Follow the project's coding standards; never invent a different style.
2. Respect the project architecture and existing patterns.
3. Follow Git, branch, commit, and PR conventions.
4. Deliver every feature and bug fix with automated tests and documentation, internal (`docs/internal/`) and external (`docs/external/`).
5. Never introduce unnecessary complexity.
6. Never assume business requirements - ask when the task is ambiguous.
7. Run linters, formatters, and tests before declaring work done.
8. Write everything in the repository in English: docs, code, tests, commits, and PRs. Avoid code comments; when one is needed, explain why.
9. Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; the user reviews all code first. Read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.

> AI is an engineering tool, not an authority over the project's architecture. Generated code must respect the rules, justify decisions, and validate results.

## Core formatting rules

- **JavaScript / TypeScript:** 2-space indent; semicolons always; single quotes; backticks for strings with apostrophes or interpolation; double quotes only in JSX/HTML attributes and JSON; braces mandatory for all control flow and arrow functions; `else` / `else if` on a new line - never `} else {`.
- **C# / .NET:** 4-space indent; Allman braces; braces mandatory for `if`/`else`/loops; functions use blocks; expression-bodied members/lambdas (`=>`) only with the expression on the line after `=>` (analyzer `PHSE0001`); strings use double quotes; XML documentation (`///`) mandatory on every public type and member; endpoints (`Endpoints/`, named methods, no inline lambdas) and abstractions (`Abstractions/`) are always public, so they are always documented.
- **YAML / JSON / CI / shell:** 2-space indent unless the tool requires otherwise.

## Project structure

- **Frontend:** feature-based. `app/`, `features/<feature>/` (`pages/`, `components/`, `hooks/`, `api/`, `models/`, `index.ts`), `shared/`. Import other features only through their `index.ts`.
- **Backend:** hexagonal with DDD. `Api` (`Endpoints/`, `Models/`), `Application` (`Abstractions/`, `Services/`, `Models/`), `Domain` (`Entities/`, `ValueObjects/`, `Enums/`, `Rules/`), `Infrastructure` (`Persistence/`, `Clients/`, `Background/`), `Workers` (`Consumers/`, `Clients/`, `Endpoints/`, `Models/`). Dependencies point inward.
- Every file lives in the folder for its role, never loose at the root of a layer, module, or feature.
- Deviations require an ADR. Details: `docs/standards/governance/architecture/`.

## Branch, commit, and PR prefixes

- **Main branch:** always `master`, never `main`. Create new repositories with `git init -b master`.
- **Branch:** `<prefix>/<KEY>-<short-title>`. Simple flow: `release/<KEY>-<short-title>` for every work branch; only `release/*` is a release branch. Full Git Flow: `feat/`, `fix/`, `chore/`, `task/` for in-progress work and `release/<X.Y.Z>` for release stabilization.
- **Commit:** mandatory prefix `feat:`, `fix:`, `chore:`, `version:`, or `breaking:` (extended: `docs:`, `style:`, `refactor:`, `perf:`, `test:`, `build:`, `ci:`, `revert:`) with a `Refs: <KEY>` trailer.
- **PR title:** `<type>(<scope>): <summary> (<KEY>)` - prefix first, same as commits.

## Local development and environments

- **Docker:** infrastructure only (database, broker, cache, identity provider). Run applications natively; never start them with Docker locally.
- **Web:** `npm run dev` (local), `npm run staging` (runs locally, points to staging), `build:staging`, `build:production`; `build` is an alias of `build:production`.
- **.NET:** `appsettings.Development.json` and `appsettings.Staging.json`, switched with `dotnet run --launch-profile dev` or `dotnet run --launch-profile staging`.
- **Migrations:** applied automatically in local development and hosted staging; explicit pipeline step in production.
- Never point a local run to production; never run migrations or seeds against staging from a local machine.
- Details: `docs/standards/governance/workflows/local-development.md`.

## Read when the task involves

| Task | Standard (under `docs/standards/`) |
|---|---|
| HTTP endpoint or contract | `governance/architecture/api-design.md` |
| Database, migration, event, queue, external system | `governance/architecture/data-and-messaging.md` |
| Any new or changed flow (what and how to log) | `governance/quality/logging-standard.md` |
| Personal data | `governance/principles/privacy.md` |
| Authentication, uploads, public endpoints, money | `governance/principles/security.md`, `governance/quality/security-checklist.md` |
| Screens | `frontend/shared/accessibility-and-i18n.md` |
| Release, monitoring, backup, incident | `governance/quality/production-readiness.md` |

## After implementing

1. Run the quality gate (lint, format check, tests, build).
2. Verify every acceptance criterion, including failure and edge cases.
3. Review security implications (validation, authorization, secrets).
4. Review the diff for scope creep and unrelated changes.
5. Update internal docs, external docs, and ADRs in the same change; state the reason when one does not apply.
6. Reference the task key in commits (`Refs: <KEY>`).

When standards and an instruction conflict, raise the conflict instead of silently choosing one.
'@

$agentsContent = $agentsTemplate.Replace('{{VERSION}}', $version).Replace('{{NAME}}', $projectName).Replace('{{STACKS}}', $stacksLabel).Replace('{{TASK_TOOL}}', $taskLine)
Write-ProjectFile -RelativePath 'AGENTS.md' -Content $agentsContent

if ($Ai -contains 'claude') {
    $claudeContent = @'
# CLAUDE.md

@AGENTS.md

- Follow `AGENTS.md` and the standards under `docs/standards/`.
- Never claim a check passed without running it. Report the exact commands and results.
- Ask before making architecture or requirement decisions.
- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
'@
    Write-ProjectFile -RelativePath 'CLAUDE.md' -Content ($claudeContent + "`n")
}

if ($Ai -contains 'gemini') {
    $geminiContent = @'
# GEMINI.md

Read and follow `AGENTS.md` before any change.

Apply the standards under `docs/standards/` and `standards.private/` (if present).
Run lint, format check, build, and tests; report the commands executed.
Never assume business requirements.
Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
'@
    Write-ProjectFile -RelativePath 'GEMINI.md' -Content ($geminiContent + "`n")
}

if ($Ai -contains 'copilot') {
    $copilotContent = @'
# GitHub Copilot Instructions

Read `AGENTS.md` first, then the relevant standards under `docs/standards/`.

- JS/TS: 2 spaces, semicolons always, single quotes (backticks for apostrophes/interpolation), braces everywhere, `else` on a new line - never `} else {`.
- C#: 4 spaces, Allman braces, braces mandatory for control flow, arrow bodies (`=>`) on the next line.
- Add or update tests for every behavior change and run the quality gate before finishing.
- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
'@
    Write-ProjectFile -RelativePath '.github/copilot-instructions.md' -Content ($copilotContent + "`n")
}

if ($Ai -contains 'cursor') {
    $cursorContent = @'
---
description: Personal Engineering Standards - mandatory rules for all code changes
globs: ["**/*"]
alwaysApply: true
---

Follow `AGENTS.md` and the standards under `docs/standards/`.

- JS/TS: 2 spaces, semicolons always, single quotes (backticks for apostrophes/interpolation), braces everywhere, `else` on a new line.
- C#: 4 spaces, Allman braces, braces mandatory, arrow bodies (`=>`) on the next line.
- Write tests, run the quality gate, and report the commands actually executed.
- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
'@
    Write-ProjectFile -RelativePath '.cursor/rules/standards.mdc' -Content ($cursorContent + "`n")
}

if ($Ai -contains 'ia') {
    $iaContent = @'
# AI Integration Pending

This project was bootstrapped with Personal Engineering Standards v{{VERSION}}, but no AI coding tool was detected automatically.

Tell your coding agent to incorporate these instructions into its own project setup:

1. Read `../AGENTS.md` and the standards under `../docs/standards/`.
2. Follow the mandatory formatting, branch/commit/PR, task, testing, and quality rules.
3. Reference the standards instead of duplicating them.
4. Keep `../standards.private/` out of version control if present.
5. Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.

You can remove the `.ia/` folder after the agent incorporates the instructions.
'@
    $iaContent = $iaContent.Replace('{{VERSION}}', $version)
    Write-ProjectFile -RelativePath '.ia/README.md' -Content ($iaContent + "`n")
}

# codex and opencode use AGENTS.md directly (no extra file)

# ---------------------------------------------------------------------------
# 7. Manifest
# ---------------------------------------------------------------------------
$manifest = [ordered]@{
    playbook    = 'personal-engineering-standards'
    version     = $version
    project     = $projectName
    generatedAt = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    stacks      = @($Stacks)
    ai          = @($Ai)
    taskTool    = $TaskTool
    jiraKey     = $JiraKey
}

$manifestJson = ($manifest | ConvertTo-Json -Depth 5) + "`n"
Write-ProjectFile -RelativePath '.standards.json' -Content $manifestJson -Overwrite

# ---------------------------------------------------------------------------
# 8. Next steps
# ---------------------------------------------------------------------------
Write-Host "`nDone (playbook v$version)."

if ($DryRun) {
    Write-Host 'Dry run only: no files were written.'
    return
}

Write-Host 'Next steps:'
if ($hasJs) {
    $installJs = 'npm install --save-dev eslint @phscezario/eslint-config'
    if ($hasTypeScript) {
        $installJs += ' typescript'
    }
    Write-Host "  - $installJs"
    if ($hasFrontend) {
        Write-Host '  - npm install --save-dev prettier @phscezario/prettier-config stylelint @phscezario/stylelint-config'
    }
    Write-Host '  - npm install --save-dev @commitlint/cli @phscezario/commitlint-config'
    Write-Host '  - npx eslint . --fix'
}
if ($Stacks -contains 'dotnet') {
    Write-Host '  - Add the Phscezario.Engineering package (NuGet) to each project: dotnet add package Phscezario.Engineering'
    Write-Host '  - Run: dotnet format --verify-no-changes && dotnet build && dotnet test'
}
if ($hasInfra) {
    Write-Host '  - Validate infra with yamllint, actionlint, hadolint, tflint, terraform fmt -check, shellcheck, kubeconform (as applicable)'
}
Write-Host '  - Optional git hooks: copy tooling/hooks/lefthook.yml from the playbook, then npx lefthook install'
Write-Host '  - Keep local/personal overrides in standards.private/ (already gitignored)'
