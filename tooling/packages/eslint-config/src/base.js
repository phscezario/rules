import js from '@eslint/js';
import stylistic from '@stylistic/eslint-plugin';
import plugin from './plugin.js';

/**
 * Base config for JavaScript (and the shared formatting layer for TypeScript and frameworks).
 *
 * Formatting rules:
 * - 2-space indentation, no tabs
 * - semicolons always required
 * - single quotes; backticks for apostrophes or interpolation; double quotes only in JSX/HTML
 * - braces mandatory for all control flow and arrow functions
 * - Stroustrup brace style: `if (condition) {` on the same line, `}` on its own line,
 *   `else` / `else if` / `catch` / `finally` on the next line
 */
export const base = [
  js.configs.recommended,
  {
    plugins: {
      '@stylistic': stylistic,
      phscezario: plugin,
    },
    linterOptions: {
      reportUnusedDisableDirectives: 'error',
    },
    rules: {
      // Correctness
      eqeqeq: ['error', 'always'],
      'no-var': 'error',
      'prefer-const': 'error',
      'no-debugger': 'error',
      'no-console': 'warn',
      'object-shorthand': ['error', 'always'],

      // Braces and control flow — personal rules
      curly: ['error', 'all'],
      '@stylistic/brace-style': ['error', 'stroustrup', { allowSingleLine: false }],
      'arrow-body-style': ['error', 'always'],
      '@stylistic/max-statements-per-line': ['error', { max: 1 }],

      // Strings and semicolons — personal rules
      '@stylistic/semi': ['error', 'always'],
      '@stylistic/quotes': ['error', 'single', { avoidEscape: false, allowTemplateLiterals: 'always' }],
      '@stylistic/jsx-quotes': ['error', 'prefer-double'],
      'phscezario/string-quotes': 'error',

      // Layout — 2 spaces and market-standard spacing
      '@stylistic/indent': ['error', 2, { SwitchCase: 1 }],
      '@stylistic/no-tabs': 'error',
      '@stylistic/eol-last': ['error', 'always'],
      '@stylistic/linebreak-style': ['error', 'unix'],
      '@stylistic/no-trailing-spaces': 'error',
      '@stylistic/no-multiple-empty-lines': ['error', { max: 1, maxEOF: 0, maxBOF: 0 }],
      '@stylistic/padded-blocks': ['error', 'never'],
      '@stylistic/comma-dangle': ['error', 'always-multiline'],
      '@stylistic/comma-spacing': ['error', { before: false, after: true }],
      '@stylistic/list-style': [
        'error',
        {
          singleLine: { spacing: 'never' },
          multiLine: { minItems: 0 },
          overrides: {
            '{}': { singleLine: { spacing: 'always' }, multiLine: { minItems: 0 } },
          },
        },
      ],
      '@stylistic/space-before-blocks': ['error', 'always'],
      '@stylistic/keyword-spacing': ['error', { before: true, after: true }],
      '@stylistic/space-infix-ops': 'error',
      '@stylistic/key-spacing': ['error', { beforeColon: false, afterColon: true }],
      '@stylistic/arrow-spacing': ['error', { before: true, after: true }],
      '@stylistic/arrow-parens': ['error', 'always'],
      '@stylistic/spaced-comment': ['error', 'always', { markers: ['/'] }],
      '@stylistic/max-len': [
        'warn',
        {
          code: 120,
          ignoreUrls: true,
          ignoreStrings: true,
          ignoreTemplateLiterals: true,
          ignoreRegExpLiterals: true,
          ignoreComments: false,
        },
      ],
    },
  },
];

export default base;
