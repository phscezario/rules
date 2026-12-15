import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { ESLint } from 'eslint';
import base from '../src/base.js';
import typescript from '../src/typescript.js';
import react from '../src/react.js';
import vue from '../src/vue.js';
import angular from '../src/angular.js';

async function lint(code, config, filePath) {
  const eslint = new ESLint({
    overrideConfigFile: true,
    overrideConfig: config,
  });
  const [result] = await eslint.lintText(code, { filePath });

  return result;
}

function errors(result) {
  return result.messages.filter((message) => message.severity === 2);
}

describe('framework configs', () => {
  it('lints React TSX with the standard formatting rules', async () => {
    const code = `type Props = {
  readonly name: string;
};

export function Greeting({ name }: Props) {
  return <div className="greeting">Hello, {name}</div>;
}
`;
    const result = await lint(code, [...base, ...typescript, ...react], 'Greeting.tsx');

    assert.deepEqual(errors(result), []);
  });

  it('lints a Vue single-file component with TypeScript', async () => {
    const code = `<script setup lang="ts">
const props = defineProps<{ readonly name: string }>();
</script>

<template>
  <div class="greeting">
    Hello, {{ props.name }}
  </div>
</template>
`;
    const result = await lint(code, [...base, ...typescript, ...vue], 'Greeting.vue');

    assert.deepEqual(errors(result), []);
  });

  it('lints an Angular component with the standard formatting rules', async () => {
    const code = `import { Component } from '@angular/core';

@Component({
  selector: 'app-greeting',
  standalone: true,
  template: '<p>Hello</p>',
})
export class GreetingComponent {}
`;
    const result = await lint(code, [...base, ...typescript, ...angular], 'greeting.component.ts');

    assert.deepEqual(errors(result), []);
  });
});
