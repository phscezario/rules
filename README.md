# Personal Engineering Standards

My personal engineering playbook: principles, workflows, coding standards, linters, AI agent rules, and project bootstrap tooling. Any project, any stack, any AI.

> Playbook version: **1.0.0** · Status: in progress

## Repository layout

```text
governance/        Principles, workflows, task management, architecture, quality
frontend/          JavaScript, TypeScript, frameworks, shared formatting configs
backend/           .NET/C#, Node standards and configs
infrastructure/    YAML, Docker, Kubernetes, Terraform, shell, CI/CD configs
ai/                AI engineering rules and tool adapters
tooling/           Linter packages, templates, git hooks, gitignore, bootstrap scripts
private/           Personal overrides (gitignored)
```

## Available now

- **Jira Task Standard** — `governance/task-management/jira-task-standard.md`
- **Jira Task Template (DDD)** — `tooling/templates/jira-task-template.md`
- **Jira Bug Template** — `tooling/templates/jira-bug-template.md`
- **Filled example** — `governance/task-management/jira-task-example.md`

## Summary format

```text
[<ProjectName>] - <Imperative, specific title>
```

Example: `[Payments] - Prevent duplicate payment capture on retry`

Estimation: Fibonacci scale `1, 2, 3, 5, 8` — tasks with **8+ points must be split**; 8 is only accepted as a justified, approved exception, and `13+` is never accepted.

Commits: Conventional Commits with a `Refs: <JIRA-KEY>` trailer.
Branches: `feature/<JIRA-KEY>-<short-kebab-title>`.

More sections (principles, git flow, JS/TS/C# rules and linters, AI instructions, init scripts) are being added incrementally.
