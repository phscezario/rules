/**
 * String delimiter rule for the personal standard:
 * - single quotes for plain strings;
 * - backticks when the string contains an apostrophe (never escape it, never use double quotes);
 * - double quotes only for JSX/HTML attributes (handled by jsx-quotes) and JSON.
 *
 * The @stylistic/quotes rule handles the plain single-quote preference. This rule covers
 * the two cases it cannot express: escaped apostrophes must become template literals, and
 * unnecessary template literals must become single-quoted strings.
 */

function toTemplateLiteral(value) {
  const escaped = value
    .replace(/\\/g, '\\\\')
    .replace(/`/g, '\\`')
    .replace(/\$\{/g, '\\${')
    .replace(/\r/g, '\\r')
    .replace(/\n/g, '\\n');

  return `\`${escaped}\``;
}

function toSingleQuoted(value) {
  const escaped = value
    .replace(/\\/g, '\\\\')
    .replace(/'/g, "\\'")
    .replace(/\r/g, '\\r')
    .replace(/\n/g, '\\n');

  return `'${escaped}'`;
}

function isDirective(node) {
  const parent = node.parent;

  return Boolean(parent && parent.type === 'ExpressionStatement' && typeof parent.directive === 'string');
}

/** @type {import('eslint').Rule.RuleModule} */
export const stringQuotesRule = {
  meta: {
    type: 'layout',
    docs: {
      description: 'Use backticks instead of double quotes or escapes when a string contains an apostrophe, and single quotes for plain strings.',
    },
    fixable: 'code',
    schema: [],
    messages: {
      useBacktick: 'Use backticks for strings containing an apostrophe instead of double quotes or escaped quotes.',
      useSingle: 'Use single quotes for strings that do not need interpolation, line breaks, or apostrophes.',
    },
  },

  create(context) {
    const sourceCode = context.sourceCode ?? context.getSourceCode();

    return {
      Literal(node) {
        if (typeof node.value !== 'string') {
          return;
        }

        const parent = node.parent;

        if (parent && parent.type === 'JSXAttribute') {
          return;
        }

        if (isDirective(node)) {
          return;
        }

        const raw = sourceCode.getText(node);

        if (raw.startsWith('"') && node.value.includes("'")) {
          context.report({
            node,
            messageId: 'useBacktick',
            fix(fixer) {
              return fixer.replaceText(node, toTemplateLiteral(node.value));
            },
          });

          return;
        }

        if (raw.startsWith("'") && raw.includes("\\'")) {
          context.report({
            node,
            messageId: 'useBacktick',
            fix(fixer) {
              return fixer.replaceText(node, toTemplateLiteral(node.value));
            },
          });
        }
      },

      TemplateLiteral(node) {
        if (node.parent && node.parent.type === 'TaggedTemplateExpression') {
          return;
        }

        if (node.expressions.length > 0 || node.quasis.length !== 1) {
          return;
        }

        const quasi = node.quasis[0];

        if (typeof quasi.value.cooked !== 'string') {
          return;
        }

        const value = quasi.value.cooked;

        if (value.includes('\n') || value.includes('\r') || value.includes("'") || value.includes('`')) {
          return;
        }

        context.report({
          node,
          messageId: 'useSingle',
          fix(fixer) {
            return fixer.replaceText(node, toSingleQuoted(value));
          },
        });
      },
    };
  },
};

export default stringQuotesRule;
