import { stringQuotesRule } from './rules/string-quotes.js';

const plugin = {
  meta: {
    name: '@phscezario/eslint-plugin',
    version: '1.0.0',
  },
  rules: {
    'string-quotes': stringQuotesRule,
  },
};

export default plugin;
