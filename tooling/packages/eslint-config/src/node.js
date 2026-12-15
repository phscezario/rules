import globals from 'globals';

/**
 * Node.js globals. Include after base (and after typescript for TS projects).
 */
export const node = [
  {
    languageOptions: {
      globals: {
        ...globals.node,
      },
    },
  },
];

export default node;
