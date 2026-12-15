import { base } from './base.js';
import { typescript } from './typescript.js';
import { reactConfig } from './react.js';
import { vue } from './vue.js';
import { angularConfig } from './angular.js';
import { node } from './node.js';
import { browser } from './browser.js';

export { base, typescript, reactConfig as react, vue, angularConfig as angular, node, browser };

export default {
  base,
  typescript,
  react: reactConfig,
  vue,
  angular: angularConfig,
  node,
  browser,
};
