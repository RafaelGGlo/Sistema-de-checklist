# Instalação e validação

## Requisitos

Os projetos são independentes e têm seus próprios manifests/lockfiles. Use `npm ci` em cada pasta. Workflows existentes usam Node 24, Java 17 e ferramentas Android. A organização foi validada com Node 26.5.0 e npm 11.17.0. Não há `engines` declarando uma versão mínima global.

Android nativo requer JDK e Android SDK/Studio conforme [APK-LOCAL.md](../frota-app/APK-LOCAL.md). iOS nativo exige macOS/Xcode e não foi validado no Windows. Um cliente Expo precisa ser compatível com SDK 57; a combinação de recursos nativos pode exigir development build.

## Preparar o projeto

```powershell
git clone https://github.com/RafaelGGlo/Sistema-de-checklist.git
cd Sistema-de-checklist
Copy-Item dashboard-frota/.env.example dashboard-frota/.env.local
Copy-Item frota-app/.env.example frota-app/.env.local
npm --prefix dashboard-frota ci
npm --prefix frota-app ci
```

Em checkout existente, preserve os `.env.local`; não os sobrescreva. Preencha URL e chave publicável de um Supabase de desenvolvimento. O painel aceita `VITE_SUPABASE_URL` e `VITE_SUPABASE_PUBLISHABLE_KEY`; o aplicativo aceita `EXPO_PUBLIC_SUPABASE_URL` e `EXPO_PUBLIC_SUPABASE_PUBLISHABLE_KEY`. O código também aceita `*_SUPABASE_ANON_KEY`. Essas configurações são embutidas no cliente e ficam visíveis; a proteção depende de Auth/RLS. `VITE_MOTORISTA_URL` é opcional para abrir o app pelo painel.

Nunca coloque `service_role`, `sb_secret_`, senha de banco ou token EAS nas variáveis do cliente. Reinicie Vite/Expo após mudar o ambiente. Configure o perfil EAS com seu próprio projeto e ambiente antes de gerar APK; a associação ao ambiente original foi removida desta versão pública.

## Inicializar uma base de desenvolvimento

1. Crie um projeto Supabase separado, sem tabelas da frota.
2. No SQL Editor desse projeto, execute **uma vez** [novo_supabase_completo.sql](../database/novo_supabase_completo.sql). Não aplique os numerados junto.
3. Crie sua conta em Authentication → Users. O trigger cria `public.usuarios` como motorista inativo.
4. No SQL Editor da base de desenvolvimento, promova somente a conta escolhida:

```sql
UPDATE public.usuarios
SET perfil = 'administrador', ativo = true
WHERE id = (
  SELECT id FROM auth.users
  WHERE lower(email) = lower('admin@example.com')
)
RETURNING id, perfil, ativo;
```

Substitua o e-mail fictício pelo da sua conta. Deve retornar exatamente uma linha. Crie contas de motoristas e ative os perfis pelo painel ou SQL autorizado. O instalador não importa usuários, senhas ou registros de outro projeto. Não execute cargas de demonstração para inicializar a estrutura.

Para criar/excluir contas pelo painel, publique a Edge Function no **projeto de desenvolvimento**, com Supabase CLI autenticada e secrets de servidor configurados:

```powershell
supabase functions deploy gerenciar-usuarios --project-ref SEU_PROJETO_DE_DESENVOLVIMENTO
```

O runtime espera `SUPABASE_URL`, `SUPABASE_ANON_KEY` e `SUPABASE_SERVICE_ROLE_KEY` no servidor. Não os copie para os clientes. O deploy é etapa do responsável pelo ambiente e não foi executado nesta organização.

## Executar

Em um terminal:

```powershell
cd dashboard-frota
npm run dev:3210
```

Em outro:

```powershell
cd frota-app
npm run web
```

Painel em http://127.0.0.1:3210; o Expo informa a porta web, normalmente 8081. Para cliente nativo use `npm start`; `npm run android` gera/executa Android quando a toolchain está disponível. Acesso web por IP depende do host/firewall e câmera pode exigir contexto seguro. Os iniciadores estão em [INICIAR.md](../INICIAR.md); executáveis são gerados por `launcher/gerar-exe.ps1` e ficam fora do Git.

## Builds

```powershell
npm --prefix dashboard-frota run build
npm --prefix dashboard-frota run preview
# Dentro de frota-app:
npx --no-install expo export --platform web --output-dir ../artifacts/organizacao-web
npx --no-install expo export --platform android --output-dir ../artifacts/organizacao-android
```

A exportação Android compila JavaScript/Hermes e **não gera APK**. Para APK siga `frota-app/APK-LOCAL.md`. Antes de builds compartilháveis, configure ambiente de desenvolvimento; Expo/Vite leem `.env.local` automaticamente. `EXPO_NO_DOTENV=1` permite validar com variáveis fictícias fornecidas explicitamente ao processo.

## Testes e lint

Na raiz:

```powershell
node --test dashboard-frota/tests/*.test.mjs frota-app/tests/*.test.mjs supabase/functions/gerenciar-usuarios/handler.test.mjs
npm --prefix dashboard-frota run lint
```

O teste `android-accessibility.test.mjs` usa os arquivos de React Native instalados; não exige APK em execução. Testes de PDF usam `pdf-lib` do aplicativo. Para validar links locais, imagens e âncoras da documentação: `node scripts/validar-documentacao.mjs` na raiz.

Para validar o SQL sem alterar manifests dos aplicativos:

```powershell
$checklistTools = Join-Path $env:TEMP 'checklist-db-tools'
npm install --prefix $checklistTools --no-audit --no-fund @electric-sql/pglite
$env:PGLITE_MODULE = ([uri](Join-Path $checklistTools 'node_modules/@electric-sql/pglite/dist/index.js')).AbsoluteUri
node database/tests/novo-supabase.mjs
```

PGlite executa PostgreSQL em memória e simula Auth/Storage; não comprova e-mail, Realtime, Storage ou Edge Function reais. A alternativa legada para base limpa, reconstituída e testada na etapa 2, é `002 → 003 → 004`. Escolha uma das entradas; não a combine com o instalador completo. Para verificar correspondência dos instaladores com suas fontes: `node scripts/gerar-sql.mjs --check`.

Testes de navegador usam Playwright externo indicado por `PLAYWRIGHT_MODULE` como URL `file:`. `dashboard-frota/tests/checklist-fotos.mjs` espera Vite em 3211; `frota-app/tests/checklist-browser.mjs` espera exportação web indicada por `CHECKLIST_WEB_ROOT`. Ambos são executados da raiz e simulam Supabase.

Na etapa 2 foram instalados ESLint 9 e `eslint-config-expo` 57, com configuração flat em `frota-app/eslint.config.js`. `npm --prefix frota-app run lint` conclui sem erros, com quatro avisos. Recomendações de React Compiler sobre efeitos/refs ficam como avisos porque esse compilador não está habilitado no projeto; regras clássicas de hooks continuam ativas. A recomendação sobre a expressão da assinatura também permanece visível. Os arquivos inativos do template Router foram arquivados como texto e não são fonte executável atual.

`npx expo install --check` passou após o alinhamento dos patches ao SDK 57. React e React Native mantiveram suas versões. Revalidar um APK/runtime novo antes de distribuir atualizações; não reaproveitar automaticamente um APK antigo após alterações de módulos nativos.

Resultados, comandos reproduzíveis, advisories e quatro apontamentos restantes estão no [relatório da etapa 2](PUBLICATION.md) e na [análise de dependências](DEPENDENCY_SECURITY.md). A exportação web/Android e o lint usam configurações públicas fictícias na validação, sem acesso à produção.
