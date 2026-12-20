# Docker Standard

## Dockerfile rules (MUST)

- **Multi-stage builds:** builder stage with SDK/compiler, final stage with minimal runtime (distroless, alpine, or slim). Never ship build tools in production images.
- **Pinned base images:** explicit version tags (e.g., `node:22.12-alpine`, `mcr.microsoft.com/dotnet/aspnet:10.0`); for production-critical images pin by digest (`@sha256:...`). Never `latest`.
- **Non-root user** in the final stage (`USER app` / numeric UID); no `root` runtime.
- **Layer ordering for cache:** copy dependency manifests and restore/install first, then copy source. Use `.dockerignore` to exclude `node_modules`, `.git`, `bin`, `obj`, tests, docs, secrets.
- **Minimize layers/artifacts:** clean package caches in the same `RUN` (`apt-get clean`, `rm -rf /var/lib/apt/lists/*`); copy only build output into the runtime stage.
- **`COPY` instead of `ADD`** unless extracting a local archive is required.
- **Pin package installs** in Dockerfiles (`npm ci`, locked restore); no `curl | bash` with unpinned scripts; verify checksums when downloading binaries.
- **No secrets in build:** never `ARG`/`ENV` secrets, keys, or tokens; use BuildKit `--secret` mounts or runtime env/secret managers.
- **`EXPOSE`** the documented port; run a single main process per container (let the orchestrator handle scaling); handle `SIGTERM` for graceful shutdown (exec form `ENTRYPOINT ["..."]`).
- **Healthcheck** when run outside an orchestrator, or rely on orchestrator probes otherwise; document it.
- **`ENV` for configuration only** (non-secret defaults like `ASPNETCORE_URLS`); runtime config injected by the platform.
- **`.dockerignore` mandatory**, at minimum: `.git`, `node_modules`, `dist`, `bin`, `obj`, `coverage`, `.env*`, `*.log`.

## Example — Node (multi-stage)

```dockerfile
# syntax=docker/dockerfile:1
FROM node:22.12-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build && npm prune --omit=dev

FROM node:22.12-alpine AS runtime
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
COPY --from=build --chown=node:node /app/package.json ./
USER node
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

## Example — .NET

```dockerfile
# syntax=docker/dockerfile:1
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY *.sln Directory.Build.props Directory.Packages.props ./
COPY src/ src/
RUN dotnet publish src/Payments.Api/Payments.Api.csproj -c Release -o /app/publish --no-restore /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "Payments.Api.dll"]
```

## Docker Compose (local development)

- **MUST** contain infrastructure only (database, broker, cache, identity provider). Applications run natively, never in local Compose; see `governance/workflows/local-development.md`.
- Commit `compose.yaml` with pinned image versions and named volumes.
- No production secrets; use `.env` (gitignored) with `.env.example` documented.
- Healthchecks on dependencies and `depends_on: condition: service_healthy` where supported.

## Linting and scanning

Copy `infrastructure/docker/hadolint.yaml` to `.hadolint.yaml`:

```yaml
failure-threshold: warning
ignored: []
```

- `hadolint Dockerfile*` in CI (fail on warning+).
- Image vulnerability scan (Trivy/Grype) before publishing; critical/high vulnerabilities block release unless accepted with owner/expiry.
- Generate SBOM where the registry/platform supports it.
- Tag with immutable version/git SHA; never deploy `latest`.
