#!/usr/bin/env bash
# Imports the Personal Engineering Standards into a project (self-contained snapshot).
# Usage:
#   ./init-project.sh --path <dir> [--name <name>] [--stacks dotnet,angular]
#                     [--ai codex,claude] [--task-tool jira] [--jira-key PAY]
#                     [--force] [--dry-run]
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: init-project.sh --path <dir> [options]

Options:
  --path, -p <dir>          Target project directory (required)
  --name, -n <name>         Project name (default: target folder name)
  --stacks <a,b>            dotnet,node,javascript,typescript,react,angular,vue,docker,kubernetes,terraform,gh-actions
  --ai <a,b>                codex,opencode,claude,copilot,cursor,gemini,ia (default: codex)
  --task-tool <tool>        jira,github,linear,azure (default: jira)
  --jira-key <KEY>          Jira project key (e.g. PAY)
  --force, -f               Overwrite generated files that already exist
  --dry-run                 Show what would be written without writing files
  --help, -h                Show this help
EOF
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLAYBOOK_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
VERSION="$(tr -d '[:space:]' < "${PLAYBOOK_ROOT}/VERSION")"

target=""
name=""
stacks=""
ai="codex"
task_tool="jira"
jira_key=""
dry_run=0
force=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --path|-p)
      target="${2:?--path requires a value}"
      shift 2
      ;;
    --name|-n)
      name="${2:?--name requires a value}"
      shift 2
      ;;
    --stacks)
      stacks="${2:?--stacks requires a value}"
      shift 2
      ;;
    --ai)
      ai="${2:?--ai requires a value}"
      shift 2
      ;;
    --task-tool)
      task_tool="${2:?--task-tool requires a value}"
      shift 2
      ;;
    --jira-key)
      jira_key="${2:?--jira-key requires a value}"
      shift 2
      ;;
    --force|-f)
      force=1
      shift
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ -z "${target}" ]]; then
  echo "Error: --path is required." >&2
  usage >&2
  exit 1
fi

case "${task_tool}" in
  jira|github|linear|azure) ;;
  *)
    echo "Error: unknown task tool '${task_tool}'." >&2
    exit 1
    ;;
esac

stack_list=()
if [[ -n "${stacks}" ]]; then
  IFS=',' read -r -a stack_list <<< "${stacks}"
fi

ai_list=()
IFS=',' read -r -a ai_list <<< "${ai}"
if [[ ${#ai_list[@]} -eq 0 ]]; then
  ai_list=("codex")
fi

valid_stacks=" dotnet node javascript typescript react angular vue docker kubernetes terraform gh-actions "
for stack in ${stack_list[@]+"${stack_list[@]}"}; do
  if [[ "${valid_stacks}" != *" ${stack} "* ]]; then
    echo "Error: unknown stack '${stack}'." >&2
    exit 1
  fi
done

valid_ai=" codex opencode claude copilot cursor gemini ia "
for agent in "${ai_list[@]}"; do
  if [[ "${valid_ai}" != *" ${agent} "* ]]; then
    echo "Error: unknown AI adapter '${agent}'." >&2
    exit 1
  fi
done

case "${target}" in
  /*) target_abs="${target}" ;;
  *) target_abs="${PWD}/${target}" ;;
esac

if [[ -z "${name}" ]]; then
  name="$(basename "${target_abs}")"
fi
if [[ -z "${name}" ]]; then
  name="Project"
fi

has_stack() {
  local candidate="$1"
  local item
  for item in ${stack_list[@]+"${stack_list[@]}"}; do
    if [[ "${item}" == "${candidate}" ]]; then
      return 0
    fi
  done
  return 1
}

has_ai() {
  local candidate="$1"
  local item
  for item in "${ai_list[@]}"; do
    if [[ "${item}" == "${candidate}" ]]; then
      return 0
    fi
  done
  return 1
}

write_file() {
  local rel="$1"
  local content="$2"
  local overwrite="${3:-0}"
  local full="${target_abs}/${rel}"

  if [[ -f "${full}" && ${force} -eq 0 && ${overwrite} -eq 0 ]]; then
    echo "  skip     ${rel} (already exists)"
    return
  fi

  if [[ ${dry_run} -eq 1 ]]; then
    echo "  dry-run  ${rel}"
    return
  fi

  mkdir -p "$(dirname "${full}")"
  printf '%s' "${content}" > "${full}"
  echo "  write    ${rel}"
}

copy_file() {
  local src_rel="$1"
  local dest_rel="$2"
  local src="${PLAYBOOK_ROOT}/${src_rel}"

  if [[ ! -f "${src}" ]]; then
    echo "Warning: playbook file not found: ${src_rel}" >&2
    return
  fi

  write_file "${dest_rel}" "$(cat "${src}")"$'\n'
}

copy_dir() {
  local src_rel="$1"
  local dest_rel="$2"
  local src_dir="${PLAYBOOK_ROOT}/${src_rel}"
  local file rel

  if [[ ! -d "${src_dir}" ]]; then
    return
  fi

  while IFS= read -r -d '' file; do
    rel="${file#"${src_dir}/"}"
    copy_file "${src_rel}/${rel}" "${dest_rel}/${rel}"
  done < <(find "${src_dir}" -type f -print0 | sort -z)
}

has_frontend=0
has_js=0
has_typescript=0
has_infra=0

if has_stack javascript || has_stack typescript || has_stack react || has_stack angular || has_stack vue; then
  has_frontend=1
fi
if has_stack javascript || has_stack typescript || has_stack react || has_stack angular || has_stack vue || has_stack node; then
  has_js=1
fi
if has_stack typescript || has_stack react || has_stack angular || has_stack vue; then
  has_typescript=1
fi
if has_stack docker || has_stack kubernetes || has_stack terraform || has_stack gh-actions; then
  has_infra=1
fi

stacks_label="none"
if [[ ${#stack_list[@]} -gt 0 ]]; then
  stacks_label="$(IFS=','; echo "${stack_list[*]}" | sed 's/,/, /g')"
fi
ai_label="$(IFS=','; echo "${ai_list[*]}" | sed 's/,/, /g')"

echo "Personal Engineering Standards v${VERSION} -> ${target_abs}"
echo "Project: ${name} | Stacks: ${stacks_label} | AI: ${ai_label}"

# 1. Documentation snapshot
echo ""
echo "Documentation snapshot:"
copy_dir "standards/governance" "docs/standards/governance"
copy_dir "standards/ai" "docs/standards/ai"
copy_dir "tooling/templates" "docs/standards/templates"

doc_dirs=()
add_doc_dir() {
  local dir="$1"
  local existing
  for existing in ${doc_dirs[@]+"${doc_dirs[@]}"}; do
    if [[ "${existing}" == "${dir}" ]]; then
      return
    fi
  done
  doc_dirs+=("${dir}")
}

if has_stack javascript; then
  add_doc_dir "frontend/javascript"
fi
if has_stack typescript; then
  add_doc_dir "frontend/typescript"
  add_doc_dir "frontend/javascript"
fi
for framework in react angular vue; do
  if has_stack "${framework}"; then
    add_doc_dir "frontend/${framework}"
    add_doc_dir "frontend/typescript"
    add_doc_dir "frontend/javascript"
  fi
done
if [[ ${has_frontend} -eq 1 ]]; then
  add_doc_dir "frontend/shared"
fi
if has_stack node; then
  add_doc_dir "backend/node"
fi
if has_stack dotnet; then
  add_doc_dir "backend/dotnet"
fi
if has_stack docker; then
  add_doc_dir "infrastructure/docker"
fi
if has_stack kubernetes; then
  add_doc_dir "infrastructure/yaml"
  add_doc_dir "infrastructure/kubernetes"
fi
if has_stack terraform; then
  add_doc_dir "infrastructure/terraform"
  add_doc_dir "infrastructure/shell"
fi
if has_stack gh-actions; then
  add_doc_dir "infrastructure/ci-cd"
  add_doc_dir "infrastructure/yaml"
  add_doc_dir "infrastructure/shell"
fi

for dir in ${doc_dirs[@]+"${doc_dirs[@]}"}; do
  copy_dir "standards/${dir}" "docs/standards/${dir}"
done

# 2. JavaScript / TypeScript configs
if [[ ${has_js} -eq 1 ]]; then
  echo ""
  echo "JavaScript / TypeScript configs:"

  eslint_imports="import base from '@phscezario/eslint-config/base';"
  eslint_configs="...base"

  if [[ ${has_typescript} -eq 1 ]]; then
    eslint_imports+=$'\n'"import typescript from '@phscezario/eslint-config/typescript';"
    eslint_configs+=", ...typescript"
  fi
  if has_stack react; then
    eslint_imports+=$'\n'"import react from '@phscezario/eslint-config/react';"
    eslint_configs+=", ...react"
  fi
  if has_stack vue; then
    eslint_imports+=$'\n'"import vue from '@phscezario/eslint-config/vue';"
    eslint_configs+=", ...vue"
  fi
  if has_stack angular; then
    eslint_imports+=$'\n'"import angular from '@phscezario/eslint-config/angular';"
    eslint_configs+=", ...angular"
  fi
  if has_stack javascript && ! has_stack react && ! has_stack vue && ! has_stack angular; then
    eslint_imports+=$'\n'"import browser from '@phscezario/eslint-config/browser';"
    eslint_configs+=", ...browser"
  fi
  if has_stack node; then
    eslint_imports+=$'\n'"import node from '@phscezario/eslint-config/node';"
    eslint_configs+=", ...node"
  fi

  eslint_content="// Generated by Personal Engineering Standards v${VERSION}"$'\n'
  eslint_content+="// Install: npm install --save-dev eslint @phscezario/eslint-config"$'\n'
  if [[ ${has_typescript} -eq 1 ]]; then
    eslint_content+="// TypeScript projects also need: npm install --save-dev typescript"$'\n'
  fi
  eslint_content+="${eslint_imports}"$'\n\n'"export default [${eslint_configs}];"$'\n'
  write_file "eslint.config.js" "${eslint_content}"

  prettier_ignore=$(cat <<'EOF'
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
EOF
)
  write_file ".prettierignore" "${prettier_ignore}"$'\n'

  if [[ ${has_frontend} -eq 1 ]]; then
    write_file "prettier.config.cjs" "module.exports = require('@phscezario/prettier-config');"$'\n'
    write_file "stylelint.config.mjs" "export default {"$'\n'"  extends: ['@phscezario/stylelint-config'],"$'\n'"};"$'\n'
  fi

  write_file "commitlint.config.cjs" "module.exports = {"$'\n'"  extends: ['@phscezario/commitlint-config'],"$'\n'"};"$'\n'
fi

# 3. .NET configs
if has_stack dotnet; then
  echo ""
  echo ".NET configs:"
  copy_file "tooling/dotnet/templates/.editorconfig" ".editorconfig"
  copy_file "tooling/dotnet/templates/Directory.Build.props" "Directory.Build.props"
  copy_file "tooling/dotnet/templates/Directory.Packages.props" "Directory.Packages.props"
fi

# 4. Infrastructure configs
if [[ ${has_infra} -eq 1 ]]; then
  echo ""
  echo "Infrastructure configs:"
  copy_file "standards/infrastructure/yaml/.yamllint" ".yamllint"
  copy_file "standards/infrastructure/shell/.shellcheckrc" ".shellcheckrc"
fi

if has_stack docker; then
  copy_file "standards/infrastructure/docker/hadolint.yaml" ".hadolint.yaml"
fi
if has_stack terraform; then
  copy_file "standards/infrastructure/terraform/.tflint.hcl" ".tflint.hcl"
fi
if has_stack gh-actions; then
  copy_file "standards/infrastructure/ci-cd/actionlint.yaml" ".github/actionlint.yaml"
fi

copy_file ".markdownlint-cli2.yaml" ".markdownlint-cli2.yaml"

if [[ ${has_js} -eq 0 ]]; then
  write_file "commitlint.config.cjs" "module.exports = {"$'\n'"  extends: ['@phscezario/commitlint-config'],"$'\n'"};"$'\n'
fi

# 5. .gitignore managed block
echo ""
echo ".gitignore:"

fragments=("base.gitignore" "secrets.gitignore")
if [[ ${has_js} -eq 1 ]]; then
  fragments+=("node.gitignore")
fi
if has_stack dotnet; then
  fragments+=("dotnet.gitignore")
fi
if has_stack docker || has_stack kubernetes || has_stack terraform; then
  fragments+=("infra.gitignore")
fi

block=""
block+="# >>> personal-engineering-standards >>>"$'\n\n'
for fragment in "${fragments[@]}"; do
  fragment_path="${PLAYBOOK_ROOT}/tooling/gitignore/${fragment}"
  if [[ -f "${fragment_path}" ]]; then
    block+="$(cat "${fragment_path}")"$'\n\n'
  fi
done
block+="# <<< personal-engineering-standards <<<"$'\n'

gitignore_full="${target_abs}/.gitignore"
if [[ ${dry_run} -eq 1 ]]; then
  echo "  dry-run  .gitignore"
else
  mkdir -p "${target_abs}"
  if [[ -f "${gitignore_full}" && ${force} -eq 0 ]]; then
    tmp_block="$(mktemp)"
    tmp_out="$(mktemp)"
    printf '%s' "${block}" > "${tmp_block}"
    if grep -q '# >>> personal-engineering-standards >>>' "${gitignore_full}"; then
      awk -v blockfile="${tmp_block}" '
        /# >>> personal-engineering-standards >>>/ {
          while ((getline line < blockfile) > 0) print line;
          skip = 1;
          next;
        }
        /# <<< personal-engineering-standards <<</ { skip = 0; next; }
        !skip { print }
      ' "${gitignore_full}" > "${tmp_out}"
      mv "${tmp_out}" "${gitignore_full}"
    else
      {
        cat "${gitignore_full}"
        printf '\n%s' "${block}"
      } > "${tmp_out}"
      mv "${tmp_out}" "${gitignore_full}"
    fi
    rm -f "${tmp_block}"
  else
    printf '%s' "${block}" > "${gitignore_full}"
  fi
  echo "  write    .gitignore (managed block)"
fi

# 6. AI entry points
echo ""
echo "AI entry points:"

task_line="${task_tool}"
if [[ -n "${jira_key}" ]]; then
  task_line="${task_tool} (project key: ${jira_key})"
fi

agents_content=$(cat <<'EOF'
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
EOF
)
agents_content="${agents_content//'{{VERSION}}'/${VERSION}}"
agents_content="${agents_content//'{{NAME}}'/${name}}"
agents_content="${agents_content//'{{STACKS}}'/${stacks_label}}"
agents_content="${agents_content//'{{TASK_TOOL}}'/${task_line}}"
write_file "AGENTS.md" "${agents_content}"$'\n'

if has_ai claude; then
  claude_content=$(cat <<'EOF'
# CLAUDE.md

@AGENTS.md

- Follow `AGENTS.md` and the standards under `docs/standards/`.
- Never claim a check passed without running it. Report the exact commands and results.
- Ask before making architecture or requirement decisions.
- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
EOF
)
  write_file "CLAUDE.md" "${claude_content}"$'\n'
fi

if has_ai gemini; then
  gemini_content=$(cat <<'EOF'
# GEMINI.md

Read and follow `AGENTS.md` before any change.

Apply the standards under `docs/standards/` and `standards.private/` (if present).
Run lint, format check, build, and tests; report the commands executed.
Never assume business requirements.
Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
EOF
)
  write_file "GEMINI.md" "${gemini_content}"$'\n'
fi

if has_ai copilot; then
  copilot_content=$(cat <<'EOF'
# GitHub Copilot Instructions

Read `AGENTS.md` first, then the relevant standards under `docs/standards/`.

- JS/TS: 2 spaces, semicolons always, single quotes (backticks for apostrophes/interpolation), braces everywhere, `else` on a new line - never `} else {`.
- C#: 4 spaces, Allman braces, braces mandatory for control flow, arrow bodies (`=>`) on the next line.
- Add or update tests for every behavior change and run the quality gate before finishing.
- Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.
EOF
)
  write_file ".github/copilot-instructions.md" "${copilot_content}"$'\n'
fi

if has_ai cursor; then
  cursor_content=$(cat <<'EOF'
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
EOF
)
  write_file ".cursor/rules/standards.mdc" "${cursor_content}"$'\n'
fi

if has_ai ia; then
  ia_content=$(cat <<'EOF'
# AI Integration Pending

This project was bootstrapped with Personal Engineering Standards v{{VERSION}}, but no AI coding tool was detected automatically.

Tell your coding agent to incorporate these instructions into its own project setup:

1. Read `../AGENTS.md` and the standards under `../docs/standards/`.
2. Follow the mandatory formatting, branch/commit/PR, task, testing, and quality rules.
3. Reference the standards instead of duplicating them.
4. Keep `../standards.private/` out of version control if present.
5. Never run a git command that changes the repository, index, working tree, or remote (`commit`, `push`, `pull`, `fetch`, `merge`, `rebase`, `checkout`, `stash`, `reset`, ...) without a direct order from the user; read-only commands (`status`, `diff`, `log`, `show`, `blame`) are allowed.

You can remove the `.ia/` folder after the agent incorporates the instructions.
EOF
)
  ia_content="${ia_content//'{{VERSION}}'/${VERSION}}"
  write_file ".ia/README.md" "${ia_content}"$'\n'
fi

# codex and opencode use AGENTS.md directly (no extra file)

# 7. Manifest
generated_at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
stacks_json=""
for stack in ${stack_list[@]+"${stack_list[@]}"}; do
  if [[ -n "${stacks_json}" ]]; then
    stacks_json+=", "
  fi
  stacks_json+="\"${stack}\""
done
ai_json=""
for agent in "${ai_list[@]}"; do
  if [[ -n "${ai_json}" ]]; then
    ai_json+=", "
  fi
  ai_json+="\"${agent}\""
done
jira_json="null"
if [[ -n "${jira_key}" ]]; then
  jira_json="\"${jira_key}\""
fi

manifest=$(cat <<EOF
{
  "playbook": "personal-engineering-standards",
  "version": "${VERSION}",
  "project": "${name}",
  "generatedAt": "${generated_at}",
  "stacks": [${stacks_json}],
  "ai": [${ai_json}],
  "taskTool": "${task_tool}",
  "jiraKey": ${jira_json}
}
EOF
)
write_file ".standards.json" "${manifest}"$'\n' 1

echo ""
echo "Done (playbook v${VERSION})."

if [[ ${dry_run} -eq 1 ]]; then
  echo "Dry run only: no files were written."
  exit 0
fi

echo "Next steps:"
if [[ ${has_js} -eq 1 ]]; then
  install_js="npm install --save-dev eslint @phscezario/eslint-config"
  if [[ ${has_typescript} -eq 1 ]]; then
    install_js+=" typescript"
  fi
  echo "  - ${install_js}"
  if [[ ${has_frontend} -eq 1 ]]; then
    echo "  - npm install --save-dev prettier @phscezario/prettier-config stylelint @phscezario/stylelint-config"
  fi
  echo "  - npm install --save-dev @commitlint/cli @phscezario/commitlint-config"
  echo "  - npx eslint . --fix"
fi
if has_stack dotnet; then
  echo "  - Add the Phscezario.Engineering package (NuGet) to each project: dotnet add package Phscezario.Engineering"
  echo "  - Run: dotnet format --verify-no-changes && dotnet build && dotnet test"
fi
if [[ ${has_infra} -eq 1 ]]; then
  echo "  - Validate infra with yamllint, actionlint, hadolint, tflint, terraform fmt -check, shellcheck, kubeconform (as applicable)"
fi
echo "  - Optional git hooks: copy tooling/hooks/lefthook.yml from the playbook, then npx lefthook install"
echo "  - Keep local/personal overrides in standards.private/ (already gitignored)"
