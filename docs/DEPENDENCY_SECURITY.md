# Auditoria individual das dependências

Data: 27/11/2026. Fontes: npm audit antes/depois, lockfiles e API pública oficial da GitHub Advisory Database. Os resultados são fotografias desse momento.

Rechecagem da preparação para o GitHub: continuam quatro apontamentos. A árvore contém Metro 0.84.5 na camada Expo e Metro 0.84.4 na cadeia React Native. A correção oficial da primeira cópia não elimina automaticamente a segunda. Fontes e decisão de preservar a árvore em [COMPATIBILITY_REVIEW.md](COMPATIBILITY_REVIEW.md). A análise abaixo registra a etapa 2.

Os **29 apontamentos** iniciais são entradas agregadas npm (7 painel + 22 app), não 29 CVEs distintos. Foram identificados **35 advisories distintos** na árvore inicial. Ao final: **0 no painel; 4 no aplicativo** (1 alta, 3 moderadas), sem críticos. Restam advisories próprios em image-size/minimatch e avisos herdados em @expo/fingerprint/expo.

## dashboard-frota

| Pacote | Instalada antes | Instalada ao final | Tipo | Gravidade inicial | Audit final |
|---|---|---|---|---|---|
| @firebase/firestore | 4.17.0 | ausente | Transitiva | high | Resolvido/removido |
| @firebase/firestore-compat | 0.4.12 | ausente | Transitiva | high | Resolvido/removido |
| @grpc/grpc-js | 1.9.16 | ausente | Transitiva | high | Resolvido/removido |
| firebase | 12.17.1 | ausente | Direta | high | Resolvido/removido |
| re2js | 2.8.6 | ausente | Transitiva | high | Resolvido/removido |
| source-map-js | 1.2.1 | 1.2.4 | Transitiva | high | Resolvido/removido |
| vite | 8.2.1 | 8.2.6 | Direta | high | Resolvido/removido |

### dashboard-frota: @firebase/firestore

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j), [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4).

### dashboard-frota: @firebase/firestore-compat

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j), [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4).

### dashboard-frota: @grpc/grpc-js

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Versões corrigidas informadas pelos advisories:** 1.13.6, 1.14.5. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j), [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4).

### dashboard-frota: firebase

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j), [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4).

### dashboard-frota: re2js

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Versões corrigidas informadas pelos advisories:** 2.8.7. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-gg6h-894w-4m9c](https://github.com/advisories/GHSA-gg6h-894w-4m9c).

### dashboard-frota: source-map-js

Transitiva PostCSS/Vite de desenvolvimento/build. DoS exige processar source map malicioso; não há entrada de motorista para source maps. Atualização na série 1.x.

**Versões corrigidas informadas pelos advisories:** 1.2.2. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-68fv-2mgg-jv7q](https://github.com/advisories/GHSA-68fv-2mgg-jv7q).

### dashboard-frota: vite

Dependência direta de desenvolvimento. Riscos de editor/comandos no Windows e exposição de arquivos exigem acesso ao servidor dev ou entradas maliciosas; não são endpoints do build estático. Atualizada por patch da série 8.2.

**Versões corrigidas informadas pelos advisories:** 8.3.3, 8.2.4, 8.1.6, 7.3.7, 6.4.4. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-698v-4r3x-3vcv](https://github.com/advisories/GHSA-698v-4r3x-3vcv), [GHSA-r825-w8mm-5pxw](https://github.com/advisories/GHSA-r825-w8mm-5pxw), [GHSA-587h-7wmj-h5pm](https://github.com/advisories/GHSA-587h-7wmj-h5pm), [GHSA-9jrq-w75r-8gcw](https://github.com/advisories/GHSA-9jrq-w75r-8gcw), [GHSA-rq7h-c2jc-7f22](https://github.com/advisories/GHSA-rq7h-c2jc-7f22), [GHSA-vfpm-58rq-9qcg](https://github.com/advisories/GHSA-vfpm-58rq-9qcg).
## frota-app

| Pacote | Instalada antes | Instalada ao final | Tipo | Gravidade inicial | Audit final |
|---|---|---|---|---|---|
| @expo/cli | 57.0.32 | 57.0.35 | Transitiva | high | Resolvido/removido |
| @expo/config | 57.0.10 | 57.0.12 | Transitiva | moderate | Resolvido/removido |
| @expo/config-plugins | 57.0.11 | 57.0.13 | Transitiva | moderate | Resolvido/removido |
| @expo/fingerprint | 0.20.14 | 0.20.17 | Transitiva | moderate | Permanece |
| @expo/metro-config | 57.0.13 | 57.0.14 | Transitiva | moderate | Resolvido/removido |
| @firebase/firestore | 4.17.0 | ausente | Transitiva | high | Resolvido/removido |
| @firebase/firestore-compat | 0.4.12 | ausente | Transitiva | high | Resolvido/removido |
| @grpc/grpc-js | 1.9.16 | ausente | Transitiva | high | Resolvido/removido |
| @react-navigation/core | 7.21.12 | 7.25.0 | Transitiva | high | Resolvido/removido |
| @xmldom/xmldom | 0.8.13, 0.9.12 | 0.8.15, 0.9.12 | Transitiva | high | Resolvido/removido |
| brace-expansion | 5.0.9 | 1.1.22, 5.1.0 | Transitiva | high | Resolvido/removido |
| decode-uri-component | 0.2.2 | ausente | Transitiva | high | Resolvido/removido |
| expo-updates | 57.0.26 | 57.0.29 | Direta | moderate | Resolvido/removido |
| firebase | 12.17.1 | ausente | Direta | high | Resolvido/removido |
| glob | 13.0.6 | 14.0.6 | Transitiva | moderate | Resolvido/removido |
| image-size | 1.2.1 | 1.2.1 | Transitiva | high | Permanece |
| minimatch | 10.2.6 | 3.1.5, 11.0.9, 10.2.6 | Transitiva | moderate | Permanece |
| node-forge | 1.4.2 | 1.4.4 | Transitiva | moderate | Resolvido/removido |
| query-string | 7.1.3 | ausente | Transitiva | high | Resolvido/removido |
| re2js | 2.8.6 | ausente | Transitiva | high | Resolvido/removido |
| shell-quote | 1.10.0 | 1.12.0 | Transitiva | critical | Resolvido/removido |
| zod | 3.25.76 | 4.6.7 | Transitiva | high | Resolvido/removido |

### frota-app: @expo/cli

Ferramenta transitiva Expo de configuração/build. Aviso herdado de glob ou Zod: exige padrões, arquivos ou coleções hostis processados pelo desenvolvedor/CI, não uma gravação de checklist. Atualizada dentro do SDK 57 e de suas dependências permitidas; sem forçar Zod 4 ou downgrade Expo 52.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4), [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249), [GHSA-mrhx-c7xc-m3w5](https://github.com/advisories/GHSA-mrhx-c7xc-m3w5).

### frota-app: @expo/config

Ferramenta transitiva Expo de configuração/build. Aviso herdado de glob ou Zod: exige padrões, arquivos ou coleções hostis processados pelo desenvolvedor/CI, não uma gravação de checklist. Atualizada dentro do SDK 57 e de suas dependências permitidas; sem forçar Zod 4 ou downgrade Expo 52.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4), [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249).

### frota-app: @expo/config-plugins

Ferramenta transitiva Expo de configuração/build. Aviso herdado de glob ou Zod: exige padrões, arquivos ou coleções hostis processados pelo desenvolvedor/CI, não uma gravação de checklist. Atualizada dentro do SDK 57 e de suas dependências permitidas; sem forçar Zod 4 ou downgrade Expo 52.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4), [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249).

### frota-app: @expo/fingerprint

Fingerprint usa padrões locais/ignorePaths e dot:true, sem optimizationLevel 2 explícito. Padrões hostis podem amplificar matching; a ausência dessa opção não elimina a falha geral. Major 10 continua exigida pelo fingerprint. Correção 11.0.1+ está fora dessa faixa e pode alterar semântica/runtime OTA; sem override forçado.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4), [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249).

### frota-app: @expo/metro-config

Ferramenta transitiva Expo de configuração/build. Aviso herdado de glob ou Zod: exige padrões, arquivos ou coleções hostis processados pelo desenvolvedor/CI, não uma gravação de checklist. Atualizada dentro do SDK 57 e de suas dependências permitidas; sem forçar Zod 4 ou downgrade Expo 52.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4), [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249).

### frota-app: @firebase/firestore

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j), [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4).

### frota-app: @firebase/firestore-compat

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j), [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4).

### frota-app: @grpc/grpc-js

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Versões corrigidas informadas pelos advisories:** 1.13.6, 1.14.5. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j), [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4).

### frota-app: @react-navigation/core

Cadeia de navegação incluída no cliente móvel. URI malformada pode causar DoS se chegar ao parser; não foi identificado deep link ativo levando entrada arbitrária ao caminho vulnerável. Atualização permitida de React Navigation 7 removeu query-string/decode-uri-component, sem override 0.2 para 0.5.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-vcc3-ghjq-m6fr](https://github.com/advisories/GHSA-vcc3-ghjq-m6fr), [GHSA-qr28-fpjm-wq7f](https://github.com/advisories/GHSA-qr28-fpjm-wq7f).

### frota-app: @xmldom/xmldom

Parser XML/plist das ferramentas de configuração, não do checklist. XML hostil fornecido ao build pode causar injeção ou consumo de recursos. Cópias atualizadas dentro das faixas 0.8/0.9 requeridas pelos pais.

**Versões corrigidas informadas pelos advisories:** 0.8.15, 0.9.12, 0.9.11, 0.8.14. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-6gmq-8vp8-gcm6](https://github.com/advisories/GHSA-6gmq-8vp8-gcm6), [GHSA-w2rr-34g9-rvrj](https://github.com/advisories/GHSA-w2rr-34g9-rvrj), [GHSA-4w3w-2rp5-g8jm](https://github.com/advisories/GHSA-4w3w-2rp5-g8jm), [GHSA-c7q8-3ch8-vqpv](https://github.com/advisories/GHSA-c7q8-3ch8-vqpv), [GHSA-27p8-2357-5qqv](https://github.com/advisories/GHSA-27p8-2357-5qqv), [GHSA-6h8r-xr42-gp59](https://github.com/advisories/GHSA-6h8r-xr42-gp59), [GHSA-8344-3jmq-59r6](https://github.com/advisories/GHSA-8344-3jmq-59r6), [GHSA-x4fp-j954-r2f4](https://github.com/advisories/GHSA-x4fp-j954-r2f4), [GHSA-965w-775f-mr7g](https://github.com/advisories/GHSA-965w-775f-mr7g), [GHSA-93r5-fhx6-vmg9](https://github.com/advisories/GHSA-93r5-fhx6-vmg9).

### frota-app: brace-expansion

Expansão transitiva de padrões em ferramentas; DoS por CPU/recursão depende de padrões hostis. Padrões do projeto são controlados localmente. Atualização compatível 5.x.

**Versões corrigidas informadas pelos advisories:** 5.0.12, 3.0.9, 2.1.7, 1.1.21, 5.0.11, 3.0.8, 2.1.6, 1.1.20, 5.0.10, 3.0.7, 2.1.5, 1.1.19. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-q2hr-2g5m-vwhr](https://github.com/advisories/GHSA-q2hr-2g5m-vwhr), [GHSA-qhr7-859c-m2p7](https://github.com/advisories/GHSA-qhr7-859c-m2p7), [GHSA-6j4f-fj2g-mc7p](https://github.com/advisories/GHSA-6j4f-fj2g-mc7p).

### frota-app: decode-uri-component

Cadeia de navegação incluída no cliente móvel. URI malformada pode causar DoS se chegar ao parser; não foi identificado deep link ativo levando entrada arbitrária ao caminho vulnerável. Atualização permitida de React Navigation 7 removeu query-string/decode-uri-component, sem override 0.2 para 0.5.

**Versões corrigidas informadas pelos advisories:** 0.5.0, 0.5.1. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-vcc3-ghjq-m6fr](https://github.com/advisories/GHSA-vcc3-ghjq-m6fr), [GHSA-qr28-fpjm-wq7f](https://github.com/advisories/GHSA-qr28-fpjm-wq7f).

### frota-app: expo-updates

Dependência direta nativa cujo aviso inicial vinha de glob nas ferramentas Node, sem evidência de exploração no cliente OTA. Patch oficial 57.0.29 aplicado. Necessária nova build/runtime compatível antes de distribuir.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4), [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249).

### frota-app: firebase

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j), [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4).

### frota-app: glob

Travessia de arquivos em ferramentas Expo; padrão/árvore hostil pode continuar consumindo recursos após cancelamento. Atualizações oficiais SDK 57 passaram a instalar glob 14 corrigido, sem override próprio.

**Versões corrigidas informadas pelos advisories:** 14.0.2. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4), [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249).

### frota-app: image-size

Ferramenta Metro lê assets locais, não as fotos capturadas em runtime. JXL/HEIF/ICNS malformados podem travar build/servidor dev. Mantida 1.2.1: a versão corrigida 2.0.3+ remove leitura síncrona por caminho usada pelo Metro 0.84.4. Incompatibilidade confirmada com 2.0.4 em processo isolado.

**Versões corrigidas informadas pelos advisories:** 2.0.3. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-5p2g-fcmc-qvqq](https://github.com/advisories/GHSA-5p2g-fcmc-qvqq), [GHSA-w3rx-r6r6-pgpr](https://github.com/advisories/GHSA-w3rx-r6r6-pgpr).

### frota-app: minimatch

Fingerprint usa padrões locais/ignorePaths e dot:true, sem optimizationLevel 2 explícito. Padrões hostis podem amplificar matching; a ausência dessa opção não elimina a falha geral. Major 10 continua exigida pelo fingerprint. Correção 11.0.1+ está fora dessa faixa e pode alterar semântica/runtime OTA; sem override forçado.

**Versões corrigidas informadas pelos advisories:** 11.0.1. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249).

### frota-app: node-forge

Criptografia/certificados nas ferramentas Expo. Riscos dependem de APIs TLS, HTTP ou Ed25519 recebendo entradas hostis; não há backend do negócio usando essas APIs. Atualização compatível 1.4.4.

**Versões corrigidas informadas pelos advisories:** 1.4.3. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-6889-vf6x-f3g5](https://github.com/advisories/GHSA-6889-vf6x-f3g5), [GHSA-w4xr-hqv8-ch44](https://github.com/advisories/GHSA-w4xr-hqv8-ch44), [GHSA-6cv4-p8m7-4r25](https://github.com/advisories/GHSA-6cv4-p8m7-4r25), [GHSA-j8rw-jp99-435v](https://github.com/advisories/GHSA-j8rw-jp99-435v).

### frota-app: query-string

Cadeia de navegação incluída no cliente móvel. URI malformada pode causar DoS se chegar ao parser; não foi identificado deep link ativo levando entrada arbitrária ao caminho vulnerável. Atualização permitida de React Navigation 7 removeu query-string/decode-uri-component, sem override 0.2 para 0.5.

**Correção:** aviso herdado; não há CVE independente deste pacote no audit. A versão final acima e os lockfiles mostram a resolução aplicada aos pacotes da cadeia.

**Fontes da cadeia:** [GHSA-vcc3-ghjq-m6fr](https://github.com/advisories/GHSA-vcc3-ghjq-m6fr), [GHSA-qr28-fpjm-wq7f](https://github.com/advisories/GHSA-qr28-fpjm-wq7f).

### frota-app: re2js

Cadeia Firebase histórica, fora das entradas ativas. Não há servidor gRPC no projeto atual. Riscos de certificados, mensagens ou regex exigiriam executar as APIs afetadas. Removida após arquivar o código, sem downgrade incompatível de Firebase.

**Versões corrigidas informadas pelos advisories:** 2.8.7. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-gg6h-894w-4m9c](https://github.com/advisories/GHSA-gg6h-894w-4m9c).

### frota-app: shell-quote

Crítica, transitiva de react-devtools-core. Injeção exige quote() com terminador de linha após token de comentário e envio a shell; não há executor de comandos do negócio. Atualizada para 1.12.0 dentro da faixa requerida.

**Versões corrigidas informadas pelos advisories:** 1.11.0. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-pqg4-j6r4-53mv](https://github.com/advisories/GHSA-pqg4-j6r4-53mv).

### frota-app: zod

Parser da CLI Expo, sem uso no formulário de negócio. DoS exige validar coleções excessivas. Correção upstream 4.6.6 não é substituição compatível direta de Zod 3; o patch oficial da CLI removeu esse pacote da árvore atual.

**Versões corrigidas informadas pelos advisories:** 4.6.6. Consultar as faixas específicas; uma versão de outra major não é automaticamente compatível.

**Fontes da cadeia:** [GHSA-mrhx-c7xc-m3w5](https://github.com/advisories/GHSA-mrhx-c7xc-m3w5).

## Limitações e correções restantes

Não foi usado npm audit fix --force, override global ou downgrade Expo 52 sugerido automaticamente. image-size 2.0.3+ remove a leitura síncrona por caminho do Metro instalado. minimatch 11.0.1+ fica fora da major 10 do fingerprint. Essas bibliotecas são ferramentas de desenvolvimento/build: o campo npm prod não comprova sua inclusão no bundle nativo. A avaliação do alcance vem da inspeção dos chamadores, sem análise binária completa de APK.

No teste isolado, image-size 1.2.1 aceitou o caminho de um PNG; 2.0.4 rejeitou a mesma chamada e aceitou apenas o buffer. A [release oficial 2.0.0](https://github.com/image-size/image-size/releases/tag/v2.0.0) documenta a remoção da API síncrona. Não foi introduzido adaptador em node_modules.

Para concluir as correções, adotar atualização suportada de Metro/fingerprint compatível com Expo/React Native, revisar runtime/assinatura e testar APK. Até lá, usar assets e padrões confiáveis e manter servidores de desenvolvimento em loopback. Não tratar a ausência de exploração comprovada como prova de impossibilidade.

## Catálogo dos advisories consultados

| Identificador | CVE | Pacote e primeira versão corrigida, com faixa afetada |
|---|---|---|
| [GHSA-m9gg-hp2v-232j](https://github.com/advisories/GHSA-m9gg-hp2v-232j) | CVE-2026-101916 | @grpc/grpc-js: 1.13.6 (< 1.13.6); @grpc/grpc-js: 1.14.5 (>= 1.14.0, < 1.14.5) |
| [GHSA-f596-whhp-79r4](https://github.com/advisories/GHSA-f596-whhp-79r4) | CVE-2026-101915 | @grpc/grpc-js: 1.13.6 (< 1.13.6); @grpc/grpc-js: 1.14.5 (>= 1.14.0, < 1.14.5) |
| [GHSA-gg6h-894w-4m9c](https://github.com/advisories/GHSA-gg6h-894w-4m9c) | CVE-2026-116795 | re2js: 2.8.7 (>= 2.2.0, < 2.8.7) |
| [GHSA-68fv-2mgg-jv7q](https://github.com/advisories/GHSA-68fv-2mgg-jv7q) | CVE-2026-93749 | source-map-js: 1.2.2 (>= 1.0.0, < 1.2.2) |
| [GHSA-698v-4r3x-3vcv](https://github.com/advisories/GHSA-698v-4r3x-3vcv) | CVE-2026-112943 | launch-editor: 2.14.2 (<= 2.14.1); vite: 8.3.3 (>= 8.3.0, <= 8.3.2); vite: 8.2.4 (>= 8.2.0, <= 8.2.3); vite: 8.1.6 (>= 8.0.0, <= 8.1.5); vite: 7.3.7 (>= 7.0.0, <= 7.3.6); vite: 6.4.4 (<= 6.4.3); vite-plus: 1.1.0 (<= 1.0.0) |
| [GHSA-r825-w8mm-5pxw](https://github.com/advisories/GHSA-r825-w8mm-5pxw) | CVE-2026-112944 | launch-editor: 2.14.2 (<= 2.14.1); vite: 8.3.3 (>= 8.3.0, <= 8.3.2); vite: 8.2.4 (>= 8.2.0, <= 8.2.3); vite: 8.1.6 (>= 8.0.0, <= 8.1.5); vite: 7.3.7 (>= 7.0.0, <= 7.3.6); vite: 6.4.4 (<= 6.4.3); vite-plus: 1.1.0 (<= 1.0.0) |
| [GHSA-587h-7wmj-h5pm](https://github.com/advisories/GHSA-587h-7wmj-h5pm) | CVE-2026-112942 | launch-editor: 2.14.2 (<= 2.14.1); vite: 8.3.3 (>= 8.3.0, <= 8.3.2); vite: 8.2.4 (>= 8.2.0, <= 8.2.3); vite: 8.1.6 (>= 8.0.0, <= 8.1.5); vite: 7.3.7 (>= 7.0.0, <= 7.3.6); vite: 6.4.4 (<= 6.4.3); vite-plus: 1.1.0 (<= 1.0.0) |
| [GHSA-9jrq-w75r-8gcw](https://github.com/advisories/GHSA-9jrq-w75r-8gcw) | CVE-2026-112945 | vite: 8.3.3 (>= 8.3.0, <= 8.3.2); vite: 8.2.4 (>= 8.2.0, <= 8.2.3); vite: 8.1.6 (>= 8.0.0, <= 8.1.5); vite: 7.3.7 (>= 7.0.0, <= 7.3.6); vite: 6.4.4 (<= 6.4.3); vite-plus: 1.1.0 (<= 1.0.0) |
| [GHSA-rq7h-c2jc-7f22](https://github.com/advisories/GHSA-rq7h-c2jc-7f22) | CVE-2026-112946 | vite: 8.3.3 (>= 8.3.0, <= 8.3.2); vite: 8.2.4 (>= 8.2.0, <= 8.2.3); vite: 8.1.6 (>= 8.0.0, <= 8.1.5); vite: 7.3.7 (>= 7.0.0, <= 7.3.6); vite: 6.4.4 (<= 6.4.3); vite-plus: 1.1.0 (<= 1.0.0) |
| [GHSA-vfpm-58rq-9qcg](https://github.com/advisories/GHSA-vfpm-58rq-9qcg) | CVE-2026-112947 | vite: 8.3.3 (>= 8.3.0, <= 8.3.2); vite: 8.2.4 (>= 8.2.0, <= 8.2.3); vite-plus: 1.1.0 (>= 0.2.8, <= 1.0.0) |
| [GHSA-6gmq-8vp8-gcm6](https://github.com/advisories/GHSA-6gmq-8vp8-gcm6) | CVE-2026-83610 | @xmldom/xmldom: 0.8.15 (>= 0.7.0, <= 0.8.14); @xmldom/xmldom: 0.9.12 (>= 0.9.0, <= 0.9.11); xmldom: não informada (<= 0.6.0) |
| [GHSA-w2rr-34g9-rvrj](https://github.com/advisories/GHSA-w2rr-34g9-rvrj) | CVE-2026-83607 | @xmldom/xmldom: 0.9.11 (>= 0.9.0, <= 0.9.10); @xmldom/xmldom: 0.8.14 (>= 0.7.0, <= 0.8.13); xmldom: não informada (<= 0.6.0) |
| [GHSA-4w3w-2rp5-g8jm](https://github.com/advisories/GHSA-4w3w-2rp5-g8jm) | CVE-2026-83605 | @xmldom/xmldom: 0.9.11 (>= 0.9.0, <= 0.9.10); @xmldom/xmldom: 0.8.14 (>= 0.7.0, <= 0.8.13); xmldom: não informada (<= 0.6.0) |
| [GHSA-c7q8-3ch8-vqpv](https://github.com/advisories/GHSA-c7q8-3ch8-vqpv) | CVE-2026-83616 | @xmldom/xmldom: 0.8.15 (>= 0.7.0, <= 0.8.14); @xmldom/xmldom: 0.9.12 (>= 0.9.0, <= 0.9.11); xmldom: não informada (<= 0.6.0) |
| [GHSA-27p8-2357-5qqv](https://github.com/advisories/GHSA-27p8-2357-5qqv) | CVE-2026-83608 | @xmldom/xmldom: 0.8.15 (>= 0.7.0, <= 0.8.14); @xmldom/xmldom: 0.9.12 (>= 0.9.0, <= 0.9.11); xmldom: não informada (<= 0.6.0) |
| [GHSA-6h8r-xr42-gp59](https://github.com/advisories/GHSA-6h8r-xr42-gp59) | CVE-2026-83611 | @xmldom/xmldom: 0.8.15 (>= 0.7.0, <= 0.8.14); @xmldom/xmldom: 0.9.12 (>= 0.9.0, <= 0.9.11); xmldom: não informada (<= 0.6.0) |
| [GHSA-8344-3jmq-59r6](https://github.com/advisories/GHSA-8344-3jmq-59r6) | CVE-2026-83613 | @xmldom/xmldom: 0.8.15 (>= 0.7.0, <= 0.8.14); @xmldom/xmldom: 0.9.12 (>= 0.9.0, <= 0.9.11); xmldom: não informada (<= 0.6.0) |
| [GHSA-x4fp-j954-r2f4](https://github.com/advisories/GHSA-x4fp-j954-r2f4) | CVE-2026-83619 | @xmldom/xmldom: 0.8.15 (>= 0.7.0, <= 0.8.14) |
| [GHSA-965w-775f-mr7g](https://github.com/advisories/GHSA-965w-775f-mr7g) | CVE-2026-83615 | @xmldom/xmldom: 0.8.15 (>= 0.7.0, <= 0.8.14); @xmldom/xmldom: 0.9.12 (>= 0.9.0, <= 0.9.11); xmldom: não informada (>= 0.1.5, <= 0.6.0) |
| [GHSA-93r5-fhx6-vmg9](https://github.com/advisories/GHSA-93r5-fhx6-vmg9) | CVE-2026-83614 | @xmldom/xmldom: 0.8.15 (>= 0.7.0, <= 0.8.14); @xmldom/xmldom: 0.9.12 (>= 0.9.0, <= 0.9.11); xmldom: não informada (>= 0.3.0, <= 0.6.0) |
| [GHSA-q2hr-2g5m-vwhr](https://github.com/advisories/GHSA-q2hr-2g5m-vwhr) | CVE-2026-102277 | brace-expansion: 5.0.12 (>= 4.0.0, < 5.0.12); brace-expansion: 3.0.9 (>= 3.0.0, < 3.0.9); brace-expansion: 2.1.7 (>= 2.0.0, < 2.1.7); brace-expansion: 1.1.21 (< 1.1.21) |
| [GHSA-qhr7-859c-m2p7](https://github.com/advisories/GHSA-qhr7-859c-m2p7) | CVE-2026-102278 | brace-expansion: 5.0.11 (>= 4.0.0, < 5.0.11); brace-expansion: 3.0.8 (>= 3.0.0, < 3.0.8); brace-expansion: 2.1.6 (>= 2.0.0, < 2.1.6); brace-expansion: 1.1.20 (< 1.1.20) |
| [GHSA-6j4f-fj2g-mc7p](https://github.com/advisories/GHSA-6j4f-fj2g-mc7p) | CVE-2026-102276 | brace-expansion: 5.0.10 (>= 4.0.0, < 5.0.10); brace-expansion: 3.0.7 (>= 3.0.0, < 3.0.7); brace-expansion: 2.1.5 (>= 2.0.0, < 2.1.5); brace-expansion: 1.1.19 (< 1.1.19) |
| [GHSA-vcc3-ghjq-m6fr](https://github.com/advisories/GHSA-vcc3-ghjq-m6fr) | CVE-2026-45822 | decode-uri-component: 0.5.0 (<= 0.4.2) |
| [GHSA-qr28-fpjm-wq7f](https://github.com/advisories/GHSA-qr28-fpjm-wq7f) | CVE-2026-118664 | decode-uri-component: 0.5.1 (<= 0.5.0) |
| [GHSA-3g3m-2fjr-6pw4](https://github.com/advisories/GHSA-3g3m-2fjr-6pw4) | CVE-2026-118773 | glob: 14.0.2 (>= 9.0.0, <= 14.0.1) |
| [GHSA-5p2g-fcmc-qvqq](https://github.com/advisories/GHSA-5p2g-fcmc-qvqq) | CVE-2025-71329 | image-size: 2.0.3 (>= 1.2.0, <= 2.0.2) |
| [GHSA-w3rx-r6r6-pgpr](https://github.com/advisories/GHSA-w3rx-r6r6-pgpr) | CVE-2025-71330 | image-size: 2.0.3 (>= 0.6.3, <= 2.0.2) |
| [GHSA-g3hv-75wg-m249](https://github.com/advisories/GHSA-g3hv-75wg-m249) | CVE-2026-118764 | minimatch: 11.0.1 (>= 7.0.0, < 11.0.1) |
| [GHSA-6889-vf6x-f3g5](https://github.com/advisories/GHSA-6889-vf6x-f3g5) | CVE-2026-125335 | node-forge: 1.4.3 (<= 1.4.2) |
| [GHSA-w4xr-hqv8-ch44](https://github.com/advisories/GHSA-w4xr-hqv8-ch44) | CVE-2026-125332 | node-forge: 1.4.3 (<= 1.4.2) |
| [GHSA-6cv4-p8m7-4r25](https://github.com/advisories/GHSA-6cv4-p8m7-4r25) | CVE-2026-125333 | node-forge: 1.4.3 (>= 0.1.2, <= 1.4.2) |
| [GHSA-j8rw-jp99-435v](https://github.com/advisories/GHSA-j8rw-jp99-435v) | CVE-2026-125334 | node-forge: 1.4.3 (<= 1.4.2) |
| [GHSA-pqg4-j6r4-53mv](https://github.com/advisories/GHSA-pqg4-j6r4-53mv) | CVE-2026-102422 | shell-quote: 1.11.0 (>= 1.8.4, < 1.11.0) |
| [GHSA-mrhx-c7xc-m3w5](https://github.com/advisories/GHSA-mrhx-c7xc-m3w5) | CVE-2023-54404 | zod: 4.6.6 (< 4.6.6) |
