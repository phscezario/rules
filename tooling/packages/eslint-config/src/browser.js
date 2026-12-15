import globals from 'globals';

/**
 * Browser globals for plain JavaScript frontend projects.
 */
export const browser = [
  {
    languageOptions: {
      globals: {
        ...globals.browser,
      },
    },
  },
];

export default browser;
