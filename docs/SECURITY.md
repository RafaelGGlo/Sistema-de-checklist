# Segurança e publicação

## Configurações públicas e segredos

URLs de projeto, chaves publicáveis/anon Supabase, configuração pública Firebase e identificadores/canais EAS são visíveis aos clientes. Não equivalem a chaves administrativas. A proteção depende de Auth, RLS e validação no servidor. Nunca usar service_role para contornar permissão no cliente.

Tokens GitHub/Expo, service_role/sb_secret, senhas de banco, keystores, dumps, arquivos locais de credenciais e fotos/assinaturas privadas devem permanecer fora do Git. `.gitignore` cobre ambientes locais, secrets, builds, executáveis gerados e scripts privados específicos. Ignorar um caminho não o remove do histórico.

## Inspeção da etapa 2 em 27/11/2026

A busca automatizada examinou textos candidatos à publicação e os 16 commits alcançáveis pelas refs locais. Procurou chaves privadas, tokens GitHub, chaves secretas Supabase, JWT service_role, credenciais em URLs de banco, senhas literais, imagens embutidas, e-mails de domínio público e placas em literais. Não encontrou segredo administrativo nos padrões pesquisados. O literal de senha e o e-mail sinalizados são fixtures de testes simulados. Não são reproduzidos valores neste documento.

As configurações públicas históricas do Firebase e do perfil EAS original foram preservadas no backup privado e removidas desta versão pública. `.env.local` dos dois projetos e `.ci-secrets/` continuam ignorados. O script de carga acoplado a conta/projeto específicos, builds e backups privados permanecem locais, fora dos candidatos.

Placas e nomes de exemplo são encontrados nas cargas e testes. O contexto dos geradores/fixtures indica dados demonstrativos, mas não permite garantir que uma combinação sintática de placa jamais coincida com um veículo real. Não importar dados operacionais reais para este repositório. A apresentação pública é genérica.

As cinco capturas publicáveis foram inspecionadas visualmente: telas reais com dados de teste, sem senha preenchida, assinatura pessoal ou foto de motorista. O DOCX foi inspecionado como referência privada: texto principal sem correspondências dos padrões de e-mail, CPF, CNPJ, telefone ou segredo examinados; há autoria, metadados, quatro comentários editoriais e uma imagem de template de evento. Não foi copiado para o Git. Antes de publicá-lo integralmente, revisar esses elementos e os direitos do material de terceiros.

A busca não abrange refs remotas não buscadas, objetos inalcançáveis, releases, logs de Actions, backups externos ou todos os formatos binários. Não certifica ausência de vazamento. Nenhuma credencial foi revogada/rotacionada e nenhum histórico reescrito. Se aparecer segredo real depois, revogar/rotacionar no provedor antes de planejar remoção do histórico com autorização.

## Dependências e exposição

A auditoria passou de 29 para 4 apontamentos: painel zero; aplicativo com 1 alta e 3 moderadas, sem críticos. Os quatro estão nas ferramentas móveis de build/fingerprint; não foi identificado caminho de entrada do motorista para os parsers afetados. Isso reduz a exposição, sem anular os advisories.

A [análise individual](DEPENDENCY_SECURITY.md) documenta os 29 apontamentos iniciais, versões instaladas/corrigidas, CVE/GHSA, tipo, alcance e compatibilidade. A atualização restante de image-size rompe a API síncrona usada pelo Metro; a de minimatch exige outra major para fingerprint. Não foi usado audit fix --force ou override para esconder os avisos.

## Antes de publicar ou distribuir

- Confirmar origem dos dados demonstrativos e autorização de divulgação da identidade/imagens.
- Definir licença com os autores; o aviso MIT Expo existente não foi convertido em licença geral.
- Manter servidores de desenvolvimento em loopback e usar apenas assets/padrões de build confiáveis enquanto houver pendências.
- Planejar atualização suportada de Metro/fingerprint e validar novo APK/runtime depois dos patches nativos.
- Homologar Auth, RLS, Edge Function, Realtime e Storage em ambiente isolado.
- Os workflows de distribuição são exclusivamente manuais, com confirmação textual e ref main; push não publica APK/release/OTA. Proteções remotas adicionais dependem de aprovação. Nenhum workflow foi executado nesta etapa.

A classificação atual, com seus limites, está em [PUBLICATION.md](PUBLICATION.md).

A preparação em branch local está em [PUBLICATION.md](PUBLICATION.md). A revisão atual de versões distinguiu as cópias Metro de Expo e React Native: há patch oficial 0.84.5, mas a cópia antiga e os quatro avisos permanecem na árvore preservada. Consulte [COMPATIBILITY_REVIEW.md](COMPATIBILITY_REVIEW.md).
