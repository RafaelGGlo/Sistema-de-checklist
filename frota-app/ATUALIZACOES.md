# Distribuição do Checklist de Frotas

## Publicação exclusivamente manual

Commits e merges, incluindo alterações em documentação, dependências ou assets, **não publicam APK, release ou atualização OTA**. Os dois workflows usam somente workflow_dispatch e exigem a ref main e uma confirmação exata. Enviar uma branch não distribui o aplicativo.

| Workflow | Confirmação necessária | Efeito quando autorizado manualmente |
|---|---|---|
| Atualizar aplicativo | PUBLICAR_OTA | Publica atualização Android no canal production do Expo |
| Gerar APK | PUBLICAR_APK | Compila APK ARM64, envia artefato e publica release no GitHub |

As confirmações são digitadas ao executar manualmente o workflow, depois da revisão da versão/runtime. Uma entrada vazia, outro texto ou outra branch faz o job de distribuição ser ignorado. As permissões globais são de leitura; somente o job manual de APK recebe contents:write. Não existe execução por push, pull_request, tag, schedule ou workflow_run.

A preparação do portfólio não executou esses workflows. Os comandos de distribuição não devem ser usados como testes locais. A manutenção futura dessa proteção pode ser conferida com `node --test scripts/tests/workflows.test.mjs` na raiz, após instalar as dependências do app.

## Configuração do responsável pela distribuição

Os workflows usam secrets EXPO_TOKEN e ANDROID_KEYSTORE_BASE64. Não colocar seus valores no Git ou logs. Base64 não protege uma chave por si só; o conteúdo deve continuar em armazenamento secreto. As variáveis EXPO_PUBLIC_SUPABASE_URL e EXPO_PUBLIC_SUPABASE_PUBLISHABLE_KEY no ambiente EAS são configurações públicas de cliente; não substituem a autorização por Auth/RLS.

As credenciais e canais preexistentes não foram alterados. Recomenda-se configurar proteção de ambiente e revisão de distribuição no GitHub após autorização do responsável. A confirmação textual do workflow evita acionamento acidental; não substitui controle de quem pode executar Actions ou alterar workflows.

## Compatibilidade nativa e atualização

Mudanças de SDK, módulos nativos, permissões ou plugins exigem nova avaliação de build/runtime. O runtimeVersion usa fingerprint. Não entregar atualização JavaScript incompatível para um APK antigo. A versão 1.0.6 de app.json e o perfil preview já estavam no workspace antes da organização; não são uma release estável criada por esta preparação.

Depois de instalar um APK compatível, o aplicativo verifica atualizações ao abrir. O botão Atualizar agora aparece quando é seguro reiniciar; o app evita interromper checklist/câmera/viagens e formulários em andamento. Esse comportamento precisa de homologação em aparelho. Não foi validado por distribuição nesta etapa.

A assinatura de desenvolvimento preexistente foi preservada para distribuição interna. Publicação em loja exige planejar assinatura própria, retenção de credenciais e processo de distribuição. Não foram gerados, enviados ou instalados APKs nesta preparação.

Fontes: [workflow_dispatch e condições](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax), [compatibilidade de runtime Expo](https://docs.expo.dev/eas-update/runtime-versions/).