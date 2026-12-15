import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { ESLint } from 'eslint';
import base from '../src/base.js';
import typescript from '../src/typescript.js';

async function lint(code, options = {}) {
  const { config = base, filePath = 'fixture.js', fix = false } = options;
  const eslint = new ESLint({
    overrideConfigFile: true,
    overrideConfig: config,
    fix,
  });
  const [result] = await eslint.lintText(code, { filePath });

  return result;
}

function ruleIds(result) {
  return result.messages.map((message) => message.ruleId);
}

const validBase = `const isActive = true;
const isPending = false;

function greet() {
  return 'hello';
}

function approve() {
  return 'approved';
}

function reject() {
  return 'rejected';
}

if (isActive) {
  greet();
}
else if (isPending) {
  approve();
}
else {
  reject();
}

const double = (value) => {
  return value * 2;
};

const message = \`user doesn't exist\`;
const plain = 'plain';
const quoted = 'say "hi"';

export { double, message, plain, quoted };
`;

describe('base config', () => {
  it('accepts code that follows the personal standard', async () => {
    const result = await lint(validBase);

    assert.deepEqual(result.messages, []);
  });

  it('requires braces on if statements', async () => {
    const result = await lint(`const ready = true;\nif (ready) console.log('ok');\n`);

    assert.ok(ruleIds(result).includes('curly'));
  });

  it('rejects } else { on the same line', async () => {
    const result = await lint(
      `const ready = true;\nif (ready) {\n  console.log('yes');\n} else {\n  console.log('no');\n}\n`,
    );

    assert.ok(ruleIds(result).includes('@stylistic/brace-style'));
  });

  it('requires braces on arrow functions', async () => {
    const result = await lint(`const double = (value) => value * 2;\nexport { double };\n`);

    assert.ok(ruleIds(result).includes('arrow-body-style'));

    const fixed = await lint(`const double = (value) => value * 2;\nexport { double };\n`, { fix: true });

    assert.match(fixed.output, /return value \* 2;/);
  });

  it('requires semicolons', async () => {
    const result = await lint(`const name = 'paulo'\nexport { name }\n`);

    assert.ok(ruleIds(result).includes('@stylistic/semi'));
  });

  it('rejects double quotes and autofixes to single quotes', async () => {
    const result = await lint(`const name = "paulo";\nexport { name };\n`);

    assert.ok(ruleIds(result).includes('@stylistic/quotes'));

    const fixed = await lint(`const name = "paulo";\nexport { name };\n`, { fix: true });

    assert.match(fixed.output, /const name = 'paulo';/);
  });

  it('uses backticks instead of double quotes for apostrophes', async () => {
    const fixed = await lint(`const message = "user's message";\nexport { message };\n`, { fix: true });

    assert.match(fixed.output, /const message = `user's message`;/);
    assert.deepEqual(fixed.messages, []);
  });

  it('reports escaped apostrophes and autofixes to backticks', async () => {
    const code = `const message = 'user\\'s message';\nexport { message };\n`;
    const result = await lint(code);

    assert.ok(ruleIds(result).includes('phscezario/string-quotes'));

    const fixed = await lint(code, { fix: true });

    assert.match(fixed.output, /const message = `user's message`;/);
    assert.deepEqual(fixed.messages, []);
  });

  it('reports unnecessary template literals and autofixes to single quotes', async () => {
    const code = 'const name = `paulo`;\nexport { name };\n';
    const result = await lint(code);

    assert.ok(ruleIds(result).includes('phscezario/string-quotes'));

    const fixed = await lint(code, { fix: true });

    assert.match(fixed.output, /const name = 'paulo';/);
    assert.deepEqual(fixed.messages, []);
  });

  it('keeps template literals with interpolation', async () => {
    const result = await lint(`const name = 'paulo';\nconst message = \`hello \${name}\`;\nexport { message };\n`);

    assert.deepEqual(result.messages, []);
  });

  it('enforces 2-space indentation', async () => {
    const result = await lint(`const ready = true;\nif (ready) {\n    console.log('yes');\n}\n`);

    assert.ok(ruleIds(result).includes('@stylistic/indent'));
  });

  it('rejects var and loose equality', async () => {
    const result = await lint(`var count = 1;\nif (count == 1) {\n  count = 2;\n}\n`);

    assert.ok(ruleIds(result).includes('no-var'));
    assert.ok(ruleIds(result).includes('eqeqeq'));
  });
});

describe('typescript config', () => {
  const config = [...base, ...typescript];

  it('accepts strict TypeScript that follows the standard', async () => {
    const code = `type User = {
  readonly id: string;
  readonly name: string;
};

export function greet(user: User): string {
  const message = \`hello, \${user.name}\`;

  return message;
}
`;
    const result = await lint(code, { config, filePath: 'fixture.ts' });

    assert.deepEqual(result.messages, []);
  });

  it('rejects explicit any', async () => {
    const code = `export function parse(value: any): string {
  return String(value);
}
`;
    const result = await lint(code, { config, filePath: 'fixture.ts' });

    assert.ok(ruleIds(result).includes('@typescript-eslint/no-explicit-any'));
  });

  it('enforces the same string and brace rules in TypeScript files', async () => {
    const code = `export function check(ready: boolean): string {
  if (ready) return "yes"; else return "no";
}
`;
    const result = await lint(code, { config, filePath: 'fixture.ts' });
    const ids = ruleIds(result);

    assert.ok(ids.includes('curly'));
    assert.ok(ids.includes('@stylistic/quotes'));
  });
});
