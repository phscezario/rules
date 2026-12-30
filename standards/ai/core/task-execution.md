# Task Execution Workflow

Default workflow for any coding agent working on a task.

## 1. Understand

- Read the task (Jira/GitHub issue) and the playbook rules for the affected domain.
- Confirm the task key, summary, acceptance criteria, and out-of-scope items.
- Locate the code and tests involved; inspect existing patterns.

## 2. Plan

- State the approach briefly, including files to change and tests to add.
- Identify risks, migrations, contracts, and dependencies.
- If the task is estimated at 8+ points or clearly too large, say so and propose a split instead of starting.

## 3. Implement

- Only when the user directly orders it (see `coding-agent-rules.md`, Git operations): create a branch following `<prefix>/<KEY>-<short-title>` when working with git: `release/<KEY>-<short-title>` in simple flow (only `release/*` is a release branch) or `feat/`, `fix/`, `chore/`, `task/` in full Git Flow.
- When ordered to commit: make small, focused commits with a mandatory prefix (`feat:`, `fix:`, `chore:`, `version:`, `breaking:`; extended types allowed) and a `Refs: <KEY>` trailer.
- When ordered to open a PR: use the same prefix at the start of the title: `<type>(<scope>): <summary> (<KEY>)`.
- Follow the domain rules and code generation guidance.
- Add/update tests alongside the code.
- Update internal and external docs in the same change (`governance/principles/documentation.md`).
- Without a direct order, leave every change uncommitted in the working tree for the user's review.

## 4. Validate

- Run formatting check, linters, build, and tests for the affected projects.
- Re-read each acceptance criterion and map it to code/tests.
- Review the diff for scope creep and unintended changes.

## 5. Report

Report back with:

- what changed and why, and the files left uncommitted for review;
- commands executed and their real results;
- acceptance criteria status;
- follow-ups, risks, or open questions.

Never mark work done with failing checks or unverified criteria.
