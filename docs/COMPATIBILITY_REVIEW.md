# Revisão de compatibilidade para publicação

Consulta em 27/11/2026 ao registro npm oficial e aos manifests instalados, sem mudar versões, ranges ou overrides nesta etapa. As quatro pendências anteriores permanecem transparentes.

| Componente | Evidência oficial e instalada | Decisão |
|---|---|---|
| Expo | Último SDK 57 consultado: 57.0.34, já instalado | Sem mudança de SDK |
| Expo Fingerprint | Linha 0.20 termina em 0.20.17; exige minimatch ^10.2.6 | Não forçar minimatch 11; continuam três avisos moderados agregados |
| image-size | Linha 1 termina em 1.2.1; correções de segurança em 2.0.3+ | Não substituir diretamente no Metro antigo, que lê caminhos sincronamente |
| Metro da camada Expo | @expo/metro 56.0.2 declara Metro 0.84.5; cópia aninhada já presente | A correção oficial 0.84.5 substitui image-size por parsers internos |
| Metro da cadeia React Native | Cópia 0.84.4 também presente, exigida pela árvore RN/Worklets/CLI; ranges dos pais ^0.84.3 | Candidato de patch 0.84.5/0.84.6 identificado, mas não foi removida a cópia antiga pela atualização conservadora do npm |

Existe, portanto, uma correção oficial do Metro dentro da família 0.84. A camada Expo já a utiliza, mas isso **não elimina automaticamente** o image-size trazido pela outra cadeia React Native. A inspeção corrigiu a simplificação anterior que tratava toda a árvore como uma única versão do Metro. Não se afirma que toda atualização disponível seja incompatível nem que já tenha sido homologada no projeto.

Foram executadas consultas e npm update direcionado a @expo/metro e Metro/config/runtime/core, com scripts de instalação desabilitados. O npm manteve a árvore e os arquivos package.json/package-lock.json idênticos ao ponto de recuperação desta etapa. Uma simulação de deduplicação mostrou mudanças adicionais em pacotes não relacionados; ela não foi aplicada, para preservar o escopo e a estabilidade do fechamento. Nenhum override, instalação forçada ou alteração manual do lockfile foi introduzido.

O próximo trabalho técnico pode avaliar a resolução completa da família Metro de React Native em um ambiente isolado, com exportações, runtime e APK. A confirmação semântica das faixas pelos manifests não substitui esses ensaios. A pendência alta image-size permanece declarada até sua efetiva retirada da árvore. Essa etapa não adiciona nova funcionalidade nem distribui artefatos.

Fontes primárias consultadas: [manifest npm @expo/metro 56.0.2](https://registry.npmjs.org/@expo%2fmetro/56.0.2), [manifest Metro 0.84.5](https://registry.npmjs.org/metro/0.84.5), [release oficial Metro 0.84.5](https://github.com/react/metro/releases/tag/v0.84.5), [manifest Fingerprint 0.20.17](https://registry.npmjs.org/@expo%2ffingerprint/0.20.17), [referência SDK 57](https://docs.expo.dev/versions/v57.0.0/), [mudança de API image-size 2](https://github.com/image-size/image-size/releases/tag/v2.0.0).