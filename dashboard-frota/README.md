# Painel administrativo

Cliente React/Vite do Checklist de Frotas para indicadores, veículos, pátio, viagens, despesas, inspeções e usuários. Entrada: `src/main.jsx` → `src/App.jsx`. `/modelo/*` contém demonstrações locais.

```powershell
npm ci
Copy-Item .env.example .env.local
# Preencha seu Supabase de desenvolvimento.
npm run dev:3210
```

`npm run build` gera `dist/`; `npm run lint` executa Oxlint. Testes locais: `node --test tests/*.test.mjs`.

Consulte o [README principal](../README.md), a [instalação](../docs/INSTALLATION.md) e a [arquitetura](../docs/ARCHITECTURE.md). Nunca use chave administrativa no ambiente Vite.