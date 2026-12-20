# Release Management

## Versioning — Semantic Versioning

`MAJOR.MINOR.PATCH` (e.g., `2.4.1`):

- **MAJOR**: incompatible public API/contract changes (`breaking:` commits).
- **MINOR**: backward-compatible new functionality (`feat:` commits).
- **PATCH**: backward-compatible bug fixes and internal changes (`fix:`, `chore:` commits).

Pre-releases: `2.0.0-rc.1`, `2.0.0-beta.2`. Build metadata is optional and not used for ordering. The playbook and published packages follow the same SemVer rules; the playbook version lives in `VERSION` and `.standards.json` records which version each project uses. Version metadata commits use the `version:` prefix (for example `version(release): bump version to 1.4.0 (PAY-220)`).

## Branch semantics

- **Simple flow (small teams):** every work branch starts with `release/<task-number-or-feature>` and targets `master`. Only `release/*` branches are considered releasable by CI/CD; other prefixes are in-progress work. A versioned release is tagged on `master` (`vX.Y.Z`) after the work is merged.
- **Full Git Flow (larger teams):** work branches use `feat/`, `fix/`, `chore/`, `task/`, etc. and merge into `develop`. The `release/<X.Y.Z>` branch is created only to stabilize a version before merging into `master`, and only `release/*` branches trigger the release pipeline.

## Release flow — full Git Flow

1. Confirm `develop` is green and all tasks for the milestone are Done.
2. Create `release/<X.Y.Z>` from `develop`.
3. Update version numbers, changelog, and docs with `version:` commits (e.g., `version(release): bump version to 1.4.0 (PAY-220)`); only release-blocking fixes are allowed from this point.
4. Open PRs: `release/<X.Y.Z>` → `master` with a `version(release):` prefix in the title; all checks green; required approvals.
5. Merge into `master` (merge commit, no squash) and tag `vX.Y.Z` on the merge commit.
6. Back-merge `master` (or the release branch) into `develop`.
7. Publish artifacts/packages from the tag; verify the deployment with smoke checks.
8. Delete the release branch.

```bash
git switch release/1.4.0
git switch master
git merge --no-ff release/1.4.0
git tag -a v1.4.0 -m "release: v1.4.0"
git push origin master --follow-tags
git switch develop
git merge --no-ff release/1.4.0
git push origin develop
```

## Release flow — simple flow

1. Work branches are created from `master` as `release/<task-number-or-feature>` (only `release/*` is a release branch prefix; `task/*` and other prefixes are in-progress work).
2. Open a PR to `master` with a Conventional prefix in the title (`feat:`, `fix:`, `chore:`, `version:`, `breaking:`) and squash merge it when green.
3. When cutting a version, add the version bump/changelog with a `version:` commit or PR (e.g., `version(release): bump version to 1.4.0 (PAY-220)`).
4. Tag `master` with `vX.Y.Z` and push the tag; publish artifacts from the tag.
5. Optionally prepare a `release/<X.Y.Z>` branch if a stabilization window is needed; it follows the full Git Flow rules.

```bash
git switch master
git pull --ff-only
git tag -a v1.4.0 -m "release: v1.4.0"
git push origin master --follow-tags
```

## Changelog

Keep `CHANGELOG.md` grouped by version (Keep a Changelog style):

```markdown
## [1.4.0] - 2026-12-15

### Added
- Payments: idempotent capture endpoint ([PAY-123])

### Fixed
- Auth: refresh token rotation on concurrent requests ([PAY-098])
```

Entries are user-facing and reference task keys. Generated changelogs (release-please, semantic-release) are welcome as long as they follow Conventional Commits and the prefix rules (`feat:`, `fix:`, `chore:`, `version:`, `breaking:`).

## Hotfix

1. Create `hotfix/<KEY>-<short-title>` from `master` (or from the latest release tag).
2. Fix + regression test; open PR to `master` with a `fix:` or `breaking:` title; approve and merge.
3. Tag `vX.Y.(Z+1)` and deploy.
4. Back-merge `master` into `develop` (in full Git Flow) and include the fix in the next release if `develop` diverged.

## Rollback

- Prefer forward-fix for small issues; use rollback for severe regressions.
- Application rollback: redeploy the previous tagged artifact.
- Database migrations must be backward-compatible (expand/contract) so the previous app version can run during rollback.
- Document the rollback procedure in the runbook and verify it after the release.

## Release checklist

- [ ] Version bumped consistently (project files, `VERSION`, package metadata) with `version:` commits
- [ ] Changelog updated
- [ ] PR title uses a valid prefix (`version(release): ...`, `feat:`, `fix:`, `breaking:`, or `chore:`)
- [ ] CI green on the release branch/PR
- [ ] Tag created and pushed
- [ ] Artifacts/packages published
- [ ] Deployment verified (smoke test, health checks, key metrics)
- [ ] Release notes shared with stakeholders
- [ ] Back-merge completed (full Git Flow)
