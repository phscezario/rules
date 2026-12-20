# Angular Standard

Extends `frontend/javascript/javascript-standard.md` and `frontend/typescript/typescript-standard.md`.

## Tooling

```bash
npm install --save-dev eslint typescript @phscezario/eslint-config
```

```js
import base from '@phscezario/eslint-config/base';
import typescript from '@phscezario/eslint-config/typescript';
import angular from '@phscezario/eslint-config/angular';

export default [...base, ...typescript, ...angular];
```

The config configures `angular-eslint` TypeScript recommended rules and inline template processing. Use Angular CLI defaults for strict templates (`strictTemplates: true`, `strictInputAccessModifiers`, `strictInjectionParameters`) and preserve them in `tsconfig.json`.

## Architecture (MUST)

- **Standalone components/directives/pipes by default** (Angular 17+). Do not add `NgModules` for new features.
- **Feature-based structure**, as defined in `frontend/shared/feature-based-architecture.md`:

```text
src/app/
  core/           # singleton services, interceptors, guards, error handling
  shared/         # reusable presentational components, pipes, directives
  features/<feature>/
    <feature>.routes.ts
    pages/        # routed components
    components/   # feature-local presentational components
    services/     # feature data access + state
    models/       # types, DTOs, view models
    index.ts      # public surface
```

- **Smart vs. presentational components:** pages inject services and manage state; components are `input()`/`output()` driven and side-effect free.
- **State:** signals for local/synchronous state (`signal`, `computed`, `linkedSignal`); RxJS for async streams/events; NgRx or a signal store only when the app has complex shared state (justify in an ADR).
- **Change detection:** `OnPush` for new components; prefer signals and `async` pipe over manual subscriptions.
- **Memory:** avoid manual `subscribe()` in components without teardown; use `takeUntilDestroyed`, `async` pipe, or signals-based APIs.
- **Dependency injection:** `inject()` in constructors/fields; provide services in `providedIn: 'root'` unless scoped to a route/feature.
- **Routing:** lazy-loaded feature routes via `loadChildren`/`loadComponent`; route guards as functions; resolve data in resolvers or feature services.
- **HTTP:** typed `HttpClient` calls in services; map DTOs to models; global error handling via interceptor; base URL from environment/config.
- **Templates:** no complex expressions or business logic; use `@if`/`@for` control flow (track by stable id); avoid calling methods that create new arrays/objects on every change detection cycle.
- **Forms:** reactive forms for anything non-trivial; strongly typed forms; custom validators as pure functions.
- **Security:** never bypass sanitization with `bypassSecurityTrust*` on untrusted data; avoid direct DOM manipulation; use `DomSanitizer` only with justification.

## Naming (MUST)

- Files: `user-profile.component.ts`, `user-profile.service.ts`, `user-profile.routes.ts` (kebab-case with type suffix); newer Angular style may drop suffixes, but be consistent per project.
- Classes: `UserProfileComponent`, `UserProfileService`; selectors `app-user-profile`; directives `[appHighlight]`; pipes `appCurrency`.

Accessibility and translations: `frontend/shared/accessibility-and-i18n.md`.

## Tests

- Unit tests with the Angular test runner (Jest or Vitest) or Karma/Jasmine on older versions; `TestBed` for components with `provideHttpClientTesting`.
- Component tests query by role/label and interact through DOM; services tested with `HttpTestingController`.
- E2E critical journeys with Playwright (or Cypress if the project already uses it).
