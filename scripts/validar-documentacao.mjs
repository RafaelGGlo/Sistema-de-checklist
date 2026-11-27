// Validação local de destinos Markdown/HTML e âncoras; não acessa a rede.
import { readFile, readdir, access } from 'node:fs/promises';
import { resolve, dirname, extname } from 'node:path';

const root = resolve(import.meta.dirname, '..');
async function markdown(dir) {
  const result = [];
  for (const entry of await readdir(dir, { withFileTypes: true })) {
    const file = resolve(dir, entry.name);
    if (entry.isDirectory()) result.push(...await markdown(file));
    else if (extname(file) === '.md') result.push(file);
  }
  return result;
}
const files = [resolve(root, 'README.md'),
  ...['dashboard-frota', 'frota-app', 'database'].map(dir => resolve(root, dir, 'README.md')),
  ...await markdown(resolve(root, 'docs'))];
const anchors = text => {
  const seen = new Map();
  return new Set([...text.matchAll(/^#{1,6}\s+(.+)$/gm)].map(([, heading]) => {
    const slug = heading.toLowerCase().replace(/[^\p{L}\p{N}_\-\s]/gu, '').replace(/\s/g, '-');
    const n = seen.get(slug) || 0;
    seen.set(slug, n + 1);
    return n ? `${slug}-${n}` : slug;
  }));
};
const errors = [];
const external = new Set();
let checked = 0;
for (const file of files) {
  const text = await readFile(file, 'utf8');
  if (text.trim().length < 80) errors.push(`${file}: documento vazio ou incompleto`);
  const targets = [...text.matchAll(/!?\[[^\]\n]*\]\(([^\s)]+)\)|\b(?:src|href)="([^"]+)"/g)];
  for (const match of targets) {
    const target = match[1] || match[2];
    if (/^https?:/.test(target)) { external.add(target); continue; }
    if (/^mailto:/.test(target)) continue;
    const [path, hash] = target.split('#');
    const destination = path ? resolve(dirname(file), decodeURIComponent(path)) : file;
    try {
      await access(destination);
      if (hash && extname(destination) === '.md' && !anchors(await readFile(destination, 'utf8')).has(decodeURIComponent(hash))) {
        throw new Error('âncora ausente');
      }
      checked++;
    } catch (error) { errors.push(`${file}: ${target} (${error.message})`); }
  }
}
if (process.argv.includes('--external')) {
  const results = [];
  for (const target of external) {
    try {
      const response = await fetch(target, { signal: AbortSignal.timeout(15000) });
      results.push({ url: target, status: response.status });
      await response.body?.cancel();
      if (!response.ok) errors.push(`${target}: HTTP ${response.status}`);
    } catch (error) { results.push({ url: target, error: error.message }); errors.push(`${target}: ${error.message}`); }
  }
  console.log(JSON.stringify({ externalLinks: results }, null, 2));
}
if (errors.length) { console.error(errors.join('\n')); process.exitCode = 1; }
else console.log(`PASS: ${checked} links, imagens e âncoras locais em ${files.length} documentos.`);
