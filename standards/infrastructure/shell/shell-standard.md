# Shell Script Standard

Applies to Bash scripts used in CI, Docker entrypoints, and operational tooling. Prefer a real programming language for complex logic; shell is for orchestration/glue.

## Header (MUST)

```bash
#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'
```

- `-e` fail on error, `-u` fail on undefined variables, `-o pipefail` propagate pipeline failures.
- LF line endings; executable bit set for scripts with shebang; no `.sh` extension required only if the project convention omits it.
- 2-space indentation; no tabs.

## Rules (MUST)

- **Quote all variable expansions:** `"${var}"`, `"$1"`, `"$(command)"`. Exceptions only in arithmetic `(( ))` or assignment RHS without spaces, with ShellCheck clean.
- Use `[[ ... ]]` for tests (not `[ ]`), and `(( ... ))` for arithmetic.
- Use `local` inside functions; declare variables close to use; avoid global mutable state.
- **Arrays** for lists: `items=("a" "b")`, iterate with `"${items[@]}"`; never parse whitespace-separated strings.
- Prefer `while IFS= read -r line; do ...; done < file` for line processing; `find -print0` + `read -r -d ''` for arbitrary filenames.
- **No `eval`**, no unquoted `$(...)` as command, no `cat` used just to pipe into another command.
- Avoid parsing `ls`; use globs or `find`.
- Temporary files: `mktemp` + `trap 'rm -rf -- "${tmp_dir}"' EXIT`.
- Validation: explicit `usage()` function; check required arguments; fail with a clear message on `stderr` and non-zero exit (`exit 1` for usage, `2` for misuse if following conventions).
- Logging: errors to `stderr` (`>&2`); messages consistent and actionable; no secrets in logs (never `set -x` in scripts handling secrets; use `set +x` around sensitive sections if xtrace is enabled).
- Check command availability when the script depends on external tools: `command -v jq >/dev/null 2>&1 || { echo "jq is required" >&2; exit 1; }`.
- Executable scripts in `scripts/` or `tooling/scripts/` with a one-line purpose comment; document usage in README/`--help`.
- Idempotent operations where practical (create-if-missing, update managed blocks).

## Example

```bash
#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

usage() {
  echo "Usage: deploy.sh --env <name> --version <semver>" >&2
}

env_name=''
version=''

while [[ $# -gt 0 ]]; do
  case "$1" in
    --env)
      env_name="${2:?--env requires a value}"
      shift 2
      ;;
    --version)
      version="${2:?--version requires a value}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "${env_name}" || -z "${version}" ]]; then
  usage
  exit 1
fi

tmp_dir="$(mktemp -d)"
trap 'rm -rf -- "${tmp_dir}"' EXIT

echo "Deploying ${version} to ${env_name}..."
```

## Tooling

Copy `infrastructure/shell/.shellcheckrc` to the project root:

```text
shell=bash
external-sources=true
source-path=SCRIPTDIR
enable=quote-safe-variables
```

- `shellcheck script.sh` must pass with zero warnings (or documented, narrow `# shellcheck disable=SCXXXX` with justification).
- Optional formatting: `shfmt -i 2 -ci -sr -d .` (2-space indent, switch-case indent, redirect operators followed by space).
- CI runs ShellCheck on changed/all scripts.

## Portability notes

- Target Bash 4+ explicitly (`#!/usr/bin/env bash`); avoid Bash 5-only features if macOS default Bash 3.2 is a target, or require a newer Bash via brew/container.
- Avoid GNU-only flags (`sed -i`, `readlink -f`, `date -d`) when macOS compatibility is needed, or guard with OS detection.
- Do not use `curl | bash` in scripts; download, verify, and execute explicitly.
