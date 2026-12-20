# Accessibility and Internationalization

## Accessibility (MUST)

Target: [WCAG 2.2](https://www.w3.org/WAI/standards-guidelines/wcag/new-in-22/) level AA.

- Semantic HTML first; ARIA only when no native element does the job.
- Everything works by keyboard, in a logical order, with visible focus that sticky headers or dialogs do not cover.
- Dialogs trap focus, close with `Esc`, and return focus to the element that opened them.
- Text contrast of at least 4.5:1 (3:1 for large text and interface components). Color is never the only signal.
- Pointer targets of at least 24 by 24 CSS pixels.
- Every input has a visible label; errors name the field and how to fix it, and are announced to screen readers.
- Login allows password managers and paste, with no puzzle as the only way in.
- Respect `prefers-reduced-motion`; layouts survive 200% zoom and a 320 px wide screen.

Automated checks (axe in component or end-to-end tests) run in CI but find only part of the problems: new screens also get a manual keyboard pass.

## Internationalization

- User-facing text **MUST** live in translation files, never in components, even with a single language.
- Keys describe meaning (`payment.capture.success`), not the text.
- Use full sentences with placeholders and the library's plural rules; never concatenate fragments.
- Format dates, numbers, and currency with `Intl` and the user's locale. Keep UTC in transit and convert only for display.
- The API returns codes; the frontend translates them.
- CI fails when a key is missing in a supported language.
