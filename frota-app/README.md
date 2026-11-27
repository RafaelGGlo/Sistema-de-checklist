# Aplicativo dos motoristas

Cliente Expo/React Native do Checklist de Frotas, apresentado como Checklist de Frotas. Login, inspeção com seis fotos e assinatura, PDF, viagens, abastecimentos e pedágios.

```powershell
npm ci
Copy-Item .env.example .env.local
# Preencha seu Supabase de desenvolvimento.
npm run web
# Ou npm start com cliente nativo compatível com SDK 57.
```

Entrada ativa: `index.js` → `src/app/index.jsx`, com React Navigation. A implementação histórica Firebase e os arquivos inativos do template foram preservados em backup privado. Firebase foi removido das dependências. Não use `reset-project` para executar o sistema.

`npm run lint` usa ESLint/Expo e termina com quatro avisos documentados. Os patches Expo foram alinhados ao SDK 57; consulte o [relatório final](../docs/PUBLICATION.md) para as quatro vulnerabilidades restantes nas ferramentas móveis e a validação necessária antes de distribuir um novo APK.

Consulte o [README principal](../README.md), a [instalação](../docs/INSTALLATION.md), o [APK local](APK-LOCAL.md) e a [distribuição existente](ATUALIZACOES.md). EAS/Updates podem usar produção: não os execute como simples validação local.
