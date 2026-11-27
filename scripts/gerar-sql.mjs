// Mantém as duas entradas de instalação a partir dos mesmos SQLs existentes.
import { readFile, writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';

const database = resolve(import.meta.dirname, '../database');
const operations = ['006_corrigir_envio_checklist.sql', '007_lancamentos_painel.sql',
  '008_operacoes_motorista.sql', '009_bloqueio_revisao.sql', '015_supabase_administracao.sql'];
const clean = text => text.replace(/^\uFEFF/, '').replace(/\r\n/g, '\n')
  .replace(/^(?:BEGIN;|COMMIT;|NOTIFY pgrst, 'reload schema';)\s*$/gm, '').trim();

async function generate(files, introduction) {
  const sections = [];
  for (const name of files) sections.push(`-- SECAO: ${name}\n${clean(await readFile(resolve(database, name), 'utf8'))}`);
  return `-- ${introduction}\n-- Gerado por node scripts/gerar-sql.mjs; editar os arquivos de origem.\nBEGIN;\n\n${sections.join('\n\n')}\n\nNOTIFY pgrst, 'reload schema';\nCOMMIT;\n`;
}

for (const [name, files, introduction] of [
  ['003_supabase_operacoes.sql', operations, 'Compatibilidade da sequencia antiga: executar APOS 002, somente em desenvolvimento. Nao apaga dados.'],
  ['novo_supabase_completo.sql', ['002_supabase.sql', ...operations], 'Instalacao completa em projeto Supabase NOVO E VAZIO. Executar uma vez; nao combinar com os numerados.'],
]) {
  const contents = await generate(files, introduction);
  const target = resolve(database, name);
  if (process.argv.includes('--check')) {
    if ((await readFile(target, 'utf8')).replace(/\r\n/g, '\n') !== contents) {
      throw new Error(`${name} diverge das fontes. Execute node scripts/gerar-sql.mjs.`);
    }
  } else await writeFile(target, contents);
}
console.log(process.argv.includes('--check') ? 'PASS: instaladores SQL correspondem às fontes.' : 'Instaladores SQL gerados.');
