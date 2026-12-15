# Release Management

## Versioning — Semantic Versioning

`MAJOR.MINOR.PATCH` (e.g., `2.4.1`):

- **MAJOR**: incompatible public API/contract changes.
- **MINOR**: backward-compatible new functionality.
- **PATCH**: backward-compatible bug fixes and internal changes.

Pre-releases: `2.0.0-rc.1`, `2.0.0-beta.2`. Build metadata is optional and not used for ordering. The playbook and published packages follow the same SemVer rules; the playbook version lives in `VERSION` and `.standards.json` records which version each project uses.

## Release flow

1. Confirm `develop` is green and all tasks for the milestone are Done.
2. Create `release/<X.Y.Z>` from `develop`.
3. Update version numbers, changelog, and docs; only release-blocking fixes are allowed from this point.
4. Open PRs: `release/<X.Y.Z>` → `main`; all checks green; required approvals.
5. Merge into `main` (merge commit, no squash) and tag `vX.Y.Z` on the merge commit.
6. Back-merge `main` (or the release branch) into `develop`.
7. Publish artifacts/packages from the tag; verify the deployment with smoke checks.
8. Delete the release branch.

```bash
git switch release/1.4.0
git switch main
git merge --no-ff release/1.4.0
git tag -a v1.4.0 -m "release: v1.4.0"
git push origin main --follow-tags
git switch develop
git merge --no-ff release/1.4.0
git push origin develop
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

Entries are user-facing and reference task keys. Generated changelogs (release-please, semantic-release) are welcome as long as they follow Conventional Commits.

## Hotfix

1. Create `hotfix/<KEY>-<short-title>` from `main` (or from the latest release tag).
2. Fix + regression test; open PR to `main`; approve and merge.
3. Tag `vX.Y.(Z+1)` and deploy.
4. Back-merge `main` into `develop` (and include the fix in the next release if `develop` diverged).

## Rollback

- Prefer forward-fix for small issues; use rollback for severe regressions.
- Application rollback: redeploy the previous tagged artifact.
- Database migrations must be backward-compatible (expand/contract) so the previous app version can run during rollback.
- Document the rollback procedure in the runbook and verify it after the release.

## Release checklist

- [ ] Version bumped consistently (project files, `VERSION`, package metadata)
- [ ] Changelog updated
- [ ] CI green on the release branch
- [ ] Tag created and pushed
- [ ] Artifacts/packages published
- [ ] Deployment verified (smoke test, health checks, key metrics)
- [ ] Release notes shared with stakeholders
- [ ] Back-merge completed
