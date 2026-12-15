import angular from 'angular-eslint';

/**
 * Angular config. Include after base and typescript:
 *
 * ```js
 * export default [...base, ...typescript, ...angularConfig];
 * ```
 */
export const angularConfig = [
  ...angular.configs.tsRecommended,
  {
    files: ['**/*.ts'],
    processor: angular.processInlineTemplates,
    rules: {
      '@angular-eslint/directive-selector': [
        'error',
        {
          type: 'attribute',
          prefix: 'app',
          style: 'camelCase',
        },
      ],
      '@angular-eslint/component-selector': [
        'error',
        {
          type: 'element',
          prefix: 'app',
          style: 'kebab-case',
        },
      ],
    },
  },
];

export default angularConfig;
