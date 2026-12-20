# Feature-Based Architecture

Every frontend project (React, Angular, Vue) **MUST** organize code by feature. A feature is a business capability (`payments`, `users`), not a technical type or a single component.

## Structure

```text
src/                    # src/app/ in Angular
  app/                  # bootstrap, routes, providers, layout (core/ in Angular)
  features/
    <feature>/
      pages/            # routed screens; compose components and hooks
      components/       # components used only by this feature
      hooks/            # state and behavior (see table below)
      api/              # HTTP calls and DTO mapping
      models/           # types, DTOs, view models
      index.ts          # public surface: the only file other code may import
  shared/
    ui/                 # reusable components without business rules
    api/                # HTTP client, interceptors
    logging/            # client logger; sends to the ingest endpoint
    lib/                # framework-agnostic utilities
```

| Framework | State and behavior folder | Data access folder |
|---|---|---|
| React | `hooks/` | `api/` |
| Vue | `composables/`, `stores/` | `api/` |
| Angular | `services/` | `services/` |

Every file lives in the folder for its role, even when it is the only one there; nothing sits loose at the feature root except `index.ts` and the route file. Create a folder only when it has a file. Tests stay next to the file they cover.

## Rules (MUST)

- Dependencies go one way: `app` -> `features` -> `shared`. `shared` never imports from `features` or `app`.
- A feature imports another feature only through its `index.ts`, never an internal file. If two features depend on each other, merge them or let `app` compose them.
- Code starts inside the feature. Move it to `shared` only when a second feature needs it and it has no business rule.
- No root-level `components/`, `hooks/`, `services/`, or `utils/` folders that mix features.
- Pages compose; components receive data and emit events; HTTP calls never live in components.
- Features are lazy-loaded by route.
- Folder names are English, kebab-case, and use the same domain terms as the backend.
- Large products may group features by area: `features/<area>/<feature>/`. Adjust the lint patterns to the extra level.

## Enforcement

Add to `eslint.config.js`. Inside a feature use relative imports; across folders use the `@/` alias.

```js
const deepFeatureImport = {
  group: ['@/features/*/*'],
  message: 'Import the feature through its index.ts.',
};

const boundaries = [
  {
    files: ['src/**/*.{js,jsx,ts,tsx,vue}'],
    rules: {
      'no-restricted-imports': ['error', { patterns: [deepFeatureImport] }],
    },
  },
  {
    files: ['src/features/**/*.{js,jsx,ts,tsx,vue}'],
    rules: {
      'no-restricted-imports': ['error', {
        patterns: [
          deepFeatureImport,
          { group: ['@/app/*'], message: 'Features do not depend on app.' },
        ],
      }],
    },
  },
  {
    files: ['src/shared/**/*.{js,jsx,ts,tsx,vue}'],
    rules: {
      'no-restricted-imports': ['error', {
        patterns: [
          { group: ['@/features/*', '@/app/*'], message: 'Shared code does not depend on features or app.' },
        ],
      }],
    },
  },
];
```

Spread it last: `export default [...base, ...typescript, ...react, ...boundaries];`. In Angular, change the globs to `src/app/features/**`, `src/app/shared/**`, and map `@/` to `src/app/`.
