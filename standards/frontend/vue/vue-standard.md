# Vue Standard

Extends `frontend/javascript/javascript-standard.md` and `frontend/typescript/typescript-standard.md`.

## Tooling

```bash
npm install --save-dev eslint typescript @phscezario/eslint-config
```

```js
import base from '@phscezario/eslint-config/base';
import typescript from '@phscezario/eslint-config/typescript';
import vue from '@phscezario/eslint-config/vue';

export default [...base, ...typescript, ...vue];
```

The config uses `eslint-plugin-vue` flat recommended and configures the Vue parser to parse `<script lang="ts">` with the TypeScript parser.

## Components (MUST)

- **Single File Components** with `<script setup lang="ts">`, `<template>` and `<style scoped>` (or CSS modules). No Options API in new code.
- **Order:** `<script setup>`, `<template>`, `<style>`; or template first — pick one convention per project (Vue style guide recommends `<script setup>` first or template first consistently). Default for this playbook: `<script setup lang="ts">` first.
- **Props and emits:** typed with `defineProps<Props>()` and `defineEmits<{ (e: 'select', id: string): void }>()`; use `withDefaults` for optional props with defaults. Avoid runtime prop objects when types are available.
- **Naming:** component files `PascalCase.vue` (`UserCard.vue`); in templates use `<UserCard />`; composables `useSomething.ts`; base components prefixed if used project-wide (`BaseButton.vue`).
- **Single root** not required in Vue 3, but keep attribute fallthrough intentional.
- **`v-for`** requires a stable `:key` (domain id); never combine `v-if` and `v-for` on the same element.
- **`v-html`** only with trusted/sanitized content; never with user input.
- **Reactivity:** `ref` for primitives/values, `reactive` for grouped objects (or `ref` consistently); avoid destructuring `props`/reactive objects without `toRefs`/`toRef`; do not mutate props.
- **Computed over watchers:** use `computed` for derived state; watchers only for side effects, with explicit source and cleanup via `onCleanup`.
- **Composables** (`useX`) own reusable stateful logic; return refs/functions explicitly; clean up listeners/timers in `onScopeDispose`/`onUnmounted`.
- **State management:** Pinia stores per feature; no global state without need; stores expose state/getters/actions, not raw mutation from components.
- **Routing:** Vue Router with lazy-loaded route components; route params validated before use.
- **Data fetching:** in composables/services (e.g., TanStack Query or fetch wrapper); components render loading/empty/error/success states.

## Structure (MUST)

Feature-based, as defined in `frontend/shared/feature-based-architecture.md`:

```text
src/
  app/            # router, plugins, layout
  features/<feature>/
    pages/        # routed screens
    components/   # feature-local components
    composables/  # state and behavior
    stores/       # Pinia stores owned by the feature
    api/          # data access for the feature
    models/       # types, DTOs, view models
    index.ts      # public surface
  shared/         # ui/, api/, lib/ without business rules
```

## Script rules

JS/TS formatting rules apply inside `<script setup>`: 2 spaces, single quotes/backticks, braces mandatory on arrow functions, `else` on a new line. In `<template>` attributes use double quotes (`class="card"`).

## Styles

Use `<style scoped>`; CSS naming kebab-case (BEM or utility classes); avoid `!important`; shared tokens/variables in a central CSS file. Stylelint uses `@phscezario/stylelint-config`.

Accessibility and translations: `frontend/shared/accessibility-and-i18n.md`.

## Tests

Vitest + Vue Test Utils; mount components with props, assert rendered output and emitted events; mock HTTP with MSW; E2E critical flows with Playwright.
