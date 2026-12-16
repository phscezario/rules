# YAML Standard

## Formatting (MUST)

- **2-space indentation**; never tabs.
- LF line endings; newline at end of file; UTF-8.
- Prefer lowercase kebab-case keys for custom configuration and Kubernetes resources (`kebab-case`); follow the schema's required casing for GitHub Actions (`runs-on`, `on`) and tool configs.
- Quote strings that could be misinterpreted: `'on'`, `'yes'`, `'no'`, version-like strings (`'1.10'`), strings starting with special characters (`*`, `&`, `!`, `%`, `@`, `` ` ``), and values containing a colon followed by a space or a `#`.
- Booleans are `true`/`false` (not `yes/no/on/off`).
- No document start `---` unless required (multi-document files); use `...` only if a tool requires it.
- Comments: one space after `#`; comments on their own line above the block, 1 space minimum before inline comments.
- Soft line length limit: 120 characters (warning).
- No duplicate keys.

## Tooling

Copy `infrastructure/yaml/.yamllint` to the project root as `.yamllint`:

```yaml
extends: default
rules:
  line-length:
    max: 120
    level: warning
  document-start: disable
  truthy:
    allowed-values: ['true', 'false']
    check-keys: false
  indentation:
    spaces: 2
    indent-sequences: consistent
```

Run: `yamllint .` (or `yamllint -c .yamllint .`).

## Style example

```yaml
service:
  name: payments-api
  replicas: 2
  environment: 'production'
  ports:
    - name: http
      port: 8080
      targetPort: http
  env:
    - name: LOG_LEVEL
      value: 'info'
    - name: DATABASE_URL
      valueFrom:
        secretKeyRef:
          name: payments-db
          key: url
```

Rules of thumb:

- Block style for mappings and sequences (`- item`), not flow style, except tiny inline lists where the schema expects them.
- Keep sequences indented under their key consistently (`indent-sequences: consistent`) within a repository.
- Never store secrets in YAML committed to git; reference secrets by name.
- Prefer anchors/aliases sparingly; readability beats DRY in configuration.
- Add a schema comment (`# yaml-language-server: $schema=...`) for configs with a known JSON Schema when the editor supports it.

## Environment-specific values

- Base manifests/configs in git; environment differences via overlays (Kustomize), Helm values per environment, or CI/CD variables.
- No production endpoints, account IDs, or credentials hardcoded; parameterize them.

## Validation

- Syntax/style: `yamllint`.
- Kubernetes: `kubeconform -strict -summary`.
- GitHub Actions: `actionlint`.
- Helm: `helm lint` + `helm template | kubeconform`.
- Always validate in CI and before committing.
