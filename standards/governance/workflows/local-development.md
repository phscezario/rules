# Local Development and Environments

How projects run on a developer machine, and how the same code switches between development and staging without editing files.

## Docker is for infrastructure only (MUST)

- Applications (APIs, workers, web apps) **MUST** run natively on the host, each with its own command. Never start a project of ours in Docker for local development.
- Docker Compose **MUST** contain only infrastructure: databases, brokers, caches, identity providers, mail catchers, storage emulators.
- Start only the applications the task needs.
- Application `Dockerfile`s still exist for CI and deployment. Building one locally is acceptable only to validate the image itself.
- AI agents **MUST NOT** add application services to the local Compose file or run applications with `docker compose up`.

```bash
docker compose up -d   # infrastructure only
dotnet run --project src/Payments.Api --launch-profile dev
npm run dev
```

## Environments

| Environment | Runs where | Points to | .NET environment name |
|---|---|---|---|
| Development | Developer machine | Local applications and local infrastructure | `Development` |
| Local against staging | Developer machine | Staging addresses | `Staging` |
| Staging | Hosted | Staging addresses | `Staging` |
| Production | Hosted | Production addresses | `Production` |

- Switching environment **MUST** be a choice of command or launch profile, never a file edit.
- There **MUST NOT** be a local command or profile that points to production.
- Local ports are fixed per application, identical in `dev` and `staging`, and listed in the README.
- Configuration is validated at startup; a missing value fails fast with the name of the key.

## Web projects: standard commands (MUST)

| Command | What it does |
|---|---|
| `npm run dev` | Runs locally, pointing to local addresses |
| `npm run staging` | Runs locally, pointing to staging addresses |
| `npm run build:staging` | Optimized build with staging configuration |
| `npm run build:production` | Optimized build with production configuration |
| `npm run build` | Alias of `build:production` |

Vite (React, Vue):

```json
{
  "scripts": {
    "dev": "vite",
    "staging": "vite --mode staging",
    "build": "npm run build:production",
    "build:staging": "tsc --noEmit && vite build --mode staging",
    "build:production": "tsc --noEmit && vite build --mode production"
  }
}
```

Angular (declare the `staging` configuration for both `build` and `serve` in `angular.json`):

```json
{
  "scripts": {
    "dev": "ng serve --configuration development",
    "staging": "ng serve --configuration staging",
    "build": "npm run build:production",
    "build:staging": "ng build --configuration staging",
    "build:production": "ng build --configuration production"
  }
}
```

Node backends keep the `dev` and `staging` names and select the file with `--env-file` (`node --watch --env-file=.env.staging src/server.js`). Other frameworks keep the same command names and use their own mechanism.

### Environment files

| File | Committed | Content |
|---|---|---|
| `.env.development.example`, `.env.staging.example` | Yes | Every variable, with real non-secret addresses and placeholders for secrets |
| `.env.development`, `.env.staging` | No | Local copy of the example |

- Keep environment-specific values out of the plain `.env`: Vite loads it in every mode.
- Everything in a web bundle is public (`VITE_*`, Angular `environment.*.ts`). Never put a secret there.
- Hosted builds receive their values from the pipeline.

### Calling staging from localhost

Prefer the dev server proxy, so the browser stays on one origin and staging CORS does not need to allow `localhost`:

```ts
import { defineConfig, loadEnv } from 'vite';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');

  return {
    server: {
      proxy: {
        '/api': { target: env.API_PROXY_TARGET, changeOrigin: true },
      },
    },
  };
});
```

`API_PROXY_TARGET` has no `VITE_` prefix on purpose: it stays out of the bundle. When login uses an identity provider, register the localhost redirect URI in the staging client only, never in production.

## .NET projects: launch profiles (MUST)

ASP.NET Core loads `appsettings.json` and then `appsettings.{Environment}.json`. The launch profile sets the environment, so choosing a profile switches the whole configuration.

| File | Content |
|---|---|
| `appsettings.json` | Values shared by every environment |
| `appsettings.Development.json` | DEV: local addresses |
| `appsettings.Staging.json` | STG: staging addresses |
| `appsettings.Production.json` | Production values that are not secret |

Commit `Properties/launchSettings.json` in every runnable project with these two profiles:

```json
{
  "$schema": "https://json.schemastore.org/launchsettings.json",
  "profiles": {
    "dev": {
      "commandName": "Project",
      "applicationUrl": "http://localhost:5100",
      "environmentVariables": {
        "ASPNETCORE_ENVIRONMENT": "Development",
        "LocalRun": "true"
      }
    },
    "staging": {
      "commandName": "Project",
      "applicationUrl": "http://localhost:5100",
      "environmentVariables": {
        "ASPNETCORE_ENVIRONMENT": "Staging",
        "LocalRun": "true"
      }
    }
  }
}
```

```bash
dotnet run --launch-profile dev
dotnet run --launch-profile staging
dotnet watch run --launch-profile staging
```

Visual Studio and Rider show the same profiles in the run menu. Workers without ASP.NET Core use `DOTNET_ENVIRONMENT` instead of `ASPNETCORE_ENVIRONMENT`.

### Secrets per environment

User Secrets load automatically only in `Development`, and one store has no separation by environment. Loading the development store in staging would silently replace staging addresses with local ones. Use a separate store for staging:

```csharp
if (builder.Environment.IsStaging() && builder.Configuration.GetValue<bool>("LocalRun"))
{
    builder.Configuration.AddUserSecrets("payments-api-staging");
}
```

```bash
dotnet user-secrets set "ConnectionStrings:Default" "<value>"
dotnet user-secrets set "ConnectionStrings:Default" "<value>" --id payments-api-staging
```

`LocalRun` exists only in the launch profile, which is not published, so hosted staging never enters this block.

### Many services at once

When a task regularly needs several services, **SHOULD** add one entry point instead of many terminals: a .NET Aspire AppHost (runs projects natively and infrastructure in containers) or a script in `scripts/`. It follows the same rule: applications native, infrastructure in Docker.

## Automatic migrations (MUST)

| Run | Migrations |
|---|---|
| Local, development | Applied automatically at startup |
| Hosted staging | Applied automatically on deploy or startup |
| Local against staging | Never applied |
| Production | Explicit, reviewed pipeline step; never at application startup |

- A local run against staging does not migrate because an unmerged branch would change the database everyone shares.
- A failed migration stops the startup; the application never runs on an outdated schema.
- Migrations are committed, and generated ones are reviewed before merge. Automatic means applied, not created.
- Only one service owns and migrates each database.

.NET with EF Core, before `app.Run()`:

```csharp
var isLocalRun = app.Configuration.GetValue<bool>("LocalRun");
var isHostedStaging = app.Environment.IsStaging() && !isLocalRun;

if (app.Environment.IsDevelopment() || isHostedStaging)
{
    await using var scope = app.Services.CreateAsyncScope();
    var database = scope.ServiceProvider.GetRequiredService<PaymentsDbContext>().Database;
    await database.MigrateAsync();
}
```

Node: npm runs `predev` before `dev`, so local development migrates and `staging` does not. Hosted staging runs `db:migrate` in the deploy step.

```json
{
  "scripts": {
    "db:migrate": "<migration tool command>",
    "predev": "npm run db:migrate"
  }
}
```

## Safety when pointing to staging (MUST)

- Staging is shared. When `LocalRun` is on and the environment is staging, do not run migrations, seeds, or resets. Hosted staging applies its own migrations (see Automatic migrations).
- Keep queue consumers and scheduled jobs off by default; a local consumer takes messages from the hosted one.
- Log the environment name and target hosts (never credentials) at startup.
- Use personal, least-privilege staging credentials.
- Never copy production data to staging or to a developer machine without anonymizing it.

## Checklist for a new project

- [ ] Compose file has infrastructure only, with pinned versions and health checks
- [ ] `dev` and `staging` work from a clean clone by following the README
- [ ] Web: the five standard commands exist
- [ ] .NET: `appsettings.Development.json`, `appsettings.Staging.json`, and both launch profiles exist
- [ ] Migrations run automatically in development and hosted staging, and not in a local run against staging
- [ ] Example environment files are current, and no secret is committed
- [ ] README lists ports, commands, and the infrastructure each application needs
