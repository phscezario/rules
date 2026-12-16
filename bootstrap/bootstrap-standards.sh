#!/usr/bin/env bash
# Detects the project stack and imports Personal Engineering Standards from GitHub.
# Place this script in a project folder and run it: bash bootstrap-standards.sh
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bootstrap-standards.sh [options]

Fetches the Personal Engineering Standards playbook from GitHub, detects the
project stack, and runs init-project.sh. If no stack is detected, asks for the
stacks interactively (or fails when stdin is not a terminal).

Options:
  --path, -p <dir>          Target project directory (default: current folder)
  --name, -n <name>         Project name (default: target folder name)
  --stacks <a,b>            Override detection (or "none"); validation runs after
  --ai <a,b>                Override AI adapter detection (fallback: ia folder)
  --task-tool <tool>        jira,github,linear,azure (default: jira)
  --jira-key <KEY>          Jira project key (e.g. PAY)
  --repo <url>              Playbook git repository (default: https://github.com/phscezario/rules.git)
  --ref <branch-or-tag>     Playbook ref to fetch (default: main)
  --playbook-path <dir>     Use a local playbook checkout instead of fetching
  --force, -f               Overwrite generated files that already exist
  --dry-run                 Show what would be written without writing files
  --keep-script             Do not remove this script after a successful run
  --help, -h                Show this help

Examples:
  bash bootstrap-standards.sh
  bash bootstrap-standards.sh --stacks dotnet,angular --ai codex,claude
  bash bootstrap-standards.sh --playbook-path ../rules --dry-run
EOF
}

repo_url="https://github.com/phscezario/rules.git"
ref="main"
playbook_path=""
target=""
name=""
stacks_arg=""
ai_arg=""
task_tool="jira"
jira_key=""
force=0
dry_run=0
keep_script=0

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
      stacks_arg="${2:?--stacks requires a value}"
      shift 2
      ;;
    --ai)
      ai_arg="${2:?--ai requires a value}"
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
    --repo)
      repo_url="${2:?--repo requires a value}"
      shift 2
      ;;
    --ref)
      ref="${2:?--ref requires a value}"
      shift 2
      ;;
    --playbook-path)
      playbook_path="${2:?--playbook-path requires a value}"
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
    --keep-script)
      keep_script=1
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

case "${task_tool}" in
  jira|github|linear|azure) ;;
  *)
    echo "Error: unknown task tool '${task_tool}'." >&2
    exit 1
    ;;
esac

if [[ -z "${target}" ]]; then
  target="${PWD}"
fi
if [[ ! -d "${target}" ]]; then
  echo "Error: target directory not found: ${target}" >&2
  exit 1
fi
target_abs="$(cd "${target}" && pwd)"

if [[ -z "${name}" ]]; then
  name="$(basename "${target_abs}")"
fi
if [[ -z "${name}" ]]; then
  name="Project"
fi

valid_stacks="dotnet node javascript typescript react angular vue docker kubernetes terraform gh-actions"
valid_ai="codex opencode claude copilot cursor gemini ia"

stacks_list=()
stacks_provided=0
if [[ -n "${stacks_arg}" ]]; then
  stacks_provided=1
  if [[ "$(printf '%s' "${stacks_arg}" | tr '[:upper:]' '[:lower:]')" == "none" ]]; then
    stacks_list=()
  else
    IFS=',' read -r -a stacks_list <<< "${stacks_arg}"
  fi
fi

ai_list=()
if [[ -n "${ai_arg}" ]]; then
  IFS=',' read -r -a ai_list <<< "${ai_arg}"
fi

normalize_names() {
  local value item
  local result=()
  for value in "$@"; do
    IFS=',' read -r -a parts <<< "${value}"
    for item in ${parts[@]+"${parts[@]}"}; do
      item="$(printf '%s' "${item}" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
      if [[ -n "${item}" ]]; then
        result+=("${item}")
      fi
    done
  done
  printf '%s\n' ${result[@]+"${result[@]}"}
}

if [[ ${#stacks_list[@]} -gt 0 ]]; then
  normalized_stacks=()
  while IFS= read -r item; do
    if [[ -n "${item}" ]]; then
      normalized_stacks+=("${item}")
    fi
  done < <(normalize_names ${stacks_list[@]+"${stacks_list[@]}"})
  stacks_list=(${normalized_stacks[@]+"${normalized_stacks[@]}"})
fi

if [[ ${#ai_list[@]} -gt 0 ]]; then
  normalized_ai=()
  while IFS= read -r item; do
    if [[ -n "${item}" ]]; then
      normalized_ai+=("${item}")
    fi
  done < <(normalize_names ${ai_list[@]+"${ai_list[@]}"})
  ai_list=(${normalized_ai[@]+"${normalized_ai[@]}"})
fi

for stack in ${stacks_list[@]+"${stacks_list[@]}"}; do
  if [[ " ${valid_stacks} " != *" ${stack} "* ]]; then
    echo "Error: unknown stack '${stack}'. Valid stacks: ${valid_stacks// /, }" >&2
    exit 1
  fi
done

for agent in ${ai_list[@]+"${ai_list[@]}"}; do
  if [[ " ${valid_ai} " != *" ${agent} "* ]]; then
    echo "Error: unknown AI adapter '${agent}'. Valid adapters: ${valid_ai// /, }" >&2
    exit 1
  fi
done

collect_files() {
  local root="$1"
  (
    cd "${root}"
    find . \
      \( -name .git -o -name node_modules -o -name bin -o -name obj -o -name dist -o -name build -o -name out -o -name artifacts -o -name coverage -o -name .next -o -name .nuxt -o -name .angular -o -name .venv -o -name venv -o -name .terraform -o -name __pycache__ -o -name .opencode \) -prune -o \
      -type f -print
  ) | sed 's#^\./##' | tr '[:upper:]' '[:lower:]'
}

has_file_pattern() {
  local pattern="$1" file
  for file in ${files[@]+"${files[@]}"}; do
    if [[ "${file}" =~ ${pattern} ]]; then
      return 0
    fi
  done
  return 1
}

package_json="${target_abs}/package.json"
has_package_json=0
package_text=""
if [[ -f "${package_json}" ]]; then
  has_package_json=1
  package_text="$(cat "${package_json}")"
fi

has_dep() {
  local escaped="${1//./\\.}"
  printf '%s' "${package_text}" | grep -Eq "\"${escaped}\"[[:space:]]*:"
}

has_any_dep() {
  local dependency
  for dependency in "$@"; do
    if has_dep "${dependency}"; then
      return 0
    fi
  done
  return 1
}

detected=()
add_detected() {
  local candidate="$1" item exists=0
  for item in ${detected[@]+"${detected[@]}"}; do
    if [[ "${item}" == "${candidate}" ]]; then
      exists=1
      break
    fi
  done
  if [[ ${exists} -eq 0 ]]; then
    detected+=("${candidate}")
  fi
}

has_detected() {
  local candidate="$1" item
  for item in ${detected[@]+"${detected[@]}"}; do
    if [[ "${item}" == "${candidate}" ]]; then
      return 0
    fi
  done
  return 1
}

if [[ ${stacks_provided} -eq 0 ]]; then
  files=()
  while IFS= read -r file; do
    if [[ -n "${file}" ]]; then
      files+=("${file}")
    fi
  done < <(collect_files "${target_abs}")

  if has_file_pattern '\.(sln|slnx|csproj|fsproj|vbproj)$'; then
    add_detected dotnet
  fi

  if [[ ${has_package_json} -eq 1 ]]; then
    has_angular=0
    if [[ -f "${target_abs}/angular.json" ]] || has_dep '@angular/core'; then
      has_angular=1
    fi

    has_react=0
    if has_any_dep react react-dom next expo react-native || has_file_pattern '(^|/)next\.config\.'; then
      has_react=1
    fi

    has_vue=0
    if has_any_dep vue nuxt || has_file_pattern '(^|/)(nuxt|vue)\.config\.'; then
      has_vue=1
    fi

    has_any_framework=0
    if [[ ${has_angular} -eq 1 || ${has_react} -eq 1 || ${has_vue} -eq 1 ]]; then
      has_any_framework=1
    fi

    has_server_dependencies=0
    if has_any_dep express fastify koa '@nestjs/core' '@hapi/hapi' hapi hono socket.io; then
      has_server_dependencies=1
    fi

    has_typescript=0
    if [[ -f "${target_abs}/tsconfig.json" ]] || has_dep typescript || has_file_pattern '\.(ts|tsx|mts|cts)$'; then
      has_typescript=1
    fi

    has_browser_hint=0
    if has_file_pattern '(^|/)(public/)?index\.html$' || has_any_dep vite webpack parcel esbuild react-scripts || has_file_pattern '(^|/)vite\.config\.'; then
      has_browser_hint=1
    fi

    if [[ ${has_any_framework} -eq 1 ]]; then
      if [[ ${has_angular} -eq 1 ]]; then
        add_detected angular
      fi
      if [[ ${has_react} -eq 1 ]]; then
        add_detected react
      fi
      if [[ ${has_vue} -eq 1 ]]; then
        add_detected vue
      fi
      if [[ ${has_server_dependencies} -eq 1 ]]; then
        add_detected node
      fi
    elif [[ ${has_server_dependencies} -eq 1 || ${has_browser_hint} -eq 0 ]]; then
      add_detected node
      if [[ ${has_typescript} -eq 1 ]]; then
        add_detected typescript
      fi
    else
      add_detected javascript
      if [[ ${has_typescript} -eq 1 ]]; then
        add_detected typescript
      fi
    fi
  fi

  if has_file_pattern '(^|/)dockerfile(\..*)?$|(^|/)(docker-)?compose(\..*)?\.ya?ml$'; then
    add_detected docker
  fi

  if has_file_pattern '(^|/)(k8s|kubernetes|helm|charts)/|(^|/)(chart\.ya?ml|kustomization\.ya?ml)$'; then
    add_detected kubernetes
  fi

  if has_file_pattern '\.(tf|tfvars)$'; then
    add_detected terraform
  fi

  if has_file_pattern '^\.github/workflows/.+\.ya?ml$'; then
    add_detected gh-actions
  fi

  for candidate in ${valid_stacks}; do
    if has_detected "${candidate}"; then
      stacks_list+=("${candidate}")
    fi
  done
fi

if [[ ${stacks_provided} -eq 0 ]]; then
  if [[ ${#stacks_list[@]} -eq 0 ]]; then
    echo ""
    echo "No project type detected automatically."
    echo "Available stacks: ${valid_stacks// /, }"
    if [[ ! -t 0 ]]; then
      echo "Error: no stacks detected. Pass --stacks (for example --stacks dotnet,angular) or --stacks none." >&2
      exit 1
    fi
    read -r -p 'Enter stacks separated by commas (or "none"): ' answer
    if [[ -z "${answer}" ]]; then
      echo "Error: no stacks provided." >&2
      exit 1
    fi
    answer_lower="$(printf '%s' "${answer}" | tr '[:upper:]' '[:lower:]')"
    if [[ "${answer_lower}" != "none" ]]; then
      prompt_stacks=()
      IFS=',' read -r -a prompt_stacks <<< "${answer}"
      while IFS= read -r item; do
        if [[ -n "${item}" ]]; then
          stacks_list+=("${item}")
        fi
      done < <(normalize_names ${prompt_stacks[@]+"${prompt_stacks[@]}"})
      for stack in ${stacks_list[@]+"${stacks_list[@]}"}; do
        if [[ " ${valid_stacks} " != *" ${stack} "* ]]; then
          echo "Error: unknown stack '${stack}'. Valid stacks: ${valid_stacks// /, }" >&2
          exit 1
        fi
      done
    fi
  fi
fi

if [[ -z "${ai_arg}" ]]; then
  ai_list=()
  if [[ -d "${target_abs}/.opencode" || -f "${target_abs}/opencode.json" || -f "${target_abs}/opencode.jsonc" ]]; then
    ai_list+=(opencode)
  fi
  if [[ -d "${target_abs}/.claude" || -f "${target_abs}/CLAUDE.md" ]]; then
    ai_list+=(claude)
  fi
  if [[ -d "${target_abs}/.cursor" ]]; then
    ai_list+=(cursor)
  fi
  if [[ -f "${target_abs}/GEMINI.md" || -d "${target_abs}/.gemini" ]]; then
    ai_list+=(gemini)
  fi
  if [[ -f "${target_abs}/.github/copilot-instructions.md" ]]; then
    ai_list+=(copilot)
  fi
  if [[ -d "${target_abs}/.ia" ]]; then
    ai_list+=(ia)
  fi
  if [[ ${#ai_list[@]} -eq 0 ]]; then
    ai_list=(ia)
  fi
fi

join_by_comma() {
  local IFS=,
  echo "$*"
}

stacks_label="none"
if [[ ${#stacks_list[@]} -gt 0 ]]; then
  stacks_label="$(join_by_comma ${stacks_list[@]+"${stacks_list[@]}"})"
  stacks_label="${stacks_label//,/, }"
fi

echo ""
echo "Project: ${name}"
echo "Target:  ${target_abs}"
echo "Stacks:  ${stacks_label}"
echo "AI:      $(join_by_comma ${ai_list[@]+"${ai_list[@]}"} | sed 's/,/, /g')"
echo ""

temp_dir=""
cleanup() {
  if [[ -n "${temp_dir}" && -d "${temp_dir}" ]]; then
    rm -rf "${temp_dir}"
  fi
}
trap cleanup EXIT

if [[ -n "${playbook_path}" ]]; then
  if [[ ! -d "${playbook_path}" ]]; then
    echo "Error: playbook path not found: ${playbook_path}" >&2
    exit 1
  fi
  playbook_root="$(cd "${playbook_path}" && pwd)"
else
  if ! command -v git >/dev/null 2>&1; then
    echo "Error: git is required to fetch the playbook from GitHub. Install git or pass --playbook-path." >&2
    exit 1
  fi
  temp_dir="$(mktemp -d)"
  echo "Fetching playbook from ${repo_url} (${ref})..."
  if ! git clone --quiet --depth 1 --branch "${ref}" "${repo_url}" "${temp_dir}"; then
    echo "Error: failed to fetch playbook from ${repo_url} (ref '${ref}')." >&2
    exit 1
  fi
  playbook_root="${temp_dir}"
fi

init_script="${playbook_root}/tooling/scripts/init-project.sh"
if [[ ! -f "${init_script}" ]]; then
  echo "Error: playbook init script not found: ${init_script}" >&2
  exit 1
fi

init_args=(
  --path "${target_abs}"
  --name "${name}"
  --stacks "$(join_by_comma ${stacks_list[@]+"${stacks_list[@]}"})"
  --ai "$(join_by_comma ${ai_list[@]+"${ai_list[@]}"})"
  --task-tool "${task_tool}"
)
if [[ -n "${jira_key}" ]]; then
  init_args+=(--jira-key "${jira_key}")
fi
if [[ ${force} -eq 1 ]]; then
  init_args+=(--force)
fi
if [[ ${dry_run} -eq 1 ]]; then
  init_args+=(--dry-run)
fi

bash "${init_script}" "${init_args[@]}"

# Remove the bootstrap copy after a successful run. Keep it on dry-run, on
# failure, when --keep-script is passed, or when running inside the playbook repo.
script_source="${BASH_SOURCE[0]:-}"
if [[ ${dry_run} -eq 0 && ${keep_script} -eq 0 && -n "${script_source}" && -f "${script_source}" ]]; then
  script_path="$(cd "$(dirname "${script_source}")" && pwd)/$(basename "${script_source}")"
  script_dir="$(dirname "${script_path}")"
  is_playbook_checkout=0
  if [[ "$(basename "${script_dir}")" == "bootstrap" && -f "${script_dir}/../tooling/scripts/init-project.sh" && -f "${script_dir}/../VERSION" ]]; then
    is_playbook_checkout=1
  fi
  if [[ ${is_playbook_checkout} -eq 0 ]]; then
    if rm -f -- "${script_path}"; then
      echo "Removed bootstrap script: ${script_path}"
    else
      echo "Warning: could not remove bootstrap script: ${script_path}" >&2
    fi
  fi
fi
