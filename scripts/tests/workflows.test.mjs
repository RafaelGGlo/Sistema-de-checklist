// Lê YAML; não executa comandos dos workflows nem acessa o GitHub.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import { createRequire } from 'node:module';
const require = createRequire(new URL('../../frota-app/package.json', import.meta.url));
const { parse } = require('yaml');
const directory = new URL('../../.github/workflows/', import.meta.url);

for (const [file, job, confirmation] of [
  ['atualizar-app.yml', 'update', 'PUBLICAR_OTA'],
  ['gerar-apk.yml', 'apk', 'PUBLICAR_APK'],
]) {
  const workflow = parse(await readFile(new URL(file, directory), 'utf8'), { uniqueKeys: true });
  test(`${file}: publicação exclusivamente manual e confirmada na main`, () => {
    assert.deepEqual(Object.keys(workflow.on), ['workflow_dispatch']);
    const input = workflow.on.workflow_dispatch.inputs.confirmacao;
    assert.equal(input.type, 'string');
    assert.equal(input.required, true);
    assert.equal(input.default, '');
    assert.equal(workflow.jobs[job].if,
      `\u0024{{ github.event_name == 'workflow_dispatch' && github.ref == 'refs/heads/main' && inputs.confirmacao == '${confirmation}' }}`);
    assert.equal(workflow.permissions.contents, 'read');
    assert.ok(workflow.jobs[job]['timeout-minutes'] <= 60);
  });
}

test('nenhum workflow de distribuição contém evento automático ou permissão global de escrita', async () => {
  for (const name of await readdir(directory)) {
    if (!/\.ya?ml$/.test(name)) continue;
    const source = await readFile(new URL(name, directory), 'utf8');
    if (!/eas update|gh release create|assembleRelease/.test(source)) continue;
    const workflow = parse(source, { uniqueKeys: true });
    assert.deepEqual(Object.keys(workflow.on), ['workflow_dispatch'], name);
    assert.equal(workflow.permissions.contents, 'read', name);
    for (const job of Object.values(workflow.jobs)) {
      assert.match(job.if, /github\.event_name == 'workflow_dispatch'/, name);
      assert.match(job.if, /inputs\.confirmacao == 'PUBLICAR_(?:APK|OTA)'/, name);
    }
  }
});
