# Arquitetura do Checklist de Frotas

## Componentes ativos

O painel entra por `dashboard-frota/src/main.jsx` e renderiza `App.jsx`. O caminho `/modelo/*` carrega `PaginasFrota.jsx`, uma demonstração com dados locais e localStorage. O aplicativo entra por `frota-app/index.js`, registra `src/app/index.jsx` e usa React Navigation. Os arquivos não importados do template Expo Router foram preservados como texto em `docs/historical/expo-template/`, sem instalar outra navegação no cliente ativo.

Os clientes criam conexões Supabase em seus respectivos `src/lib/supabase.js`. Os adaptadores `src/lib/frota.js` convertem campos SQL para os nomes usados pelas interfaces e concentram autenticação, consultas e chamadas RPC. Não há API Node própria em execução.

## Fluxo operacional

```mermaid
sequenceDiagram
  actor Motorista
  participant App as Expo
  participant Auth as Supabase Auth
  participant SQL as Data API e PostgreSQL
  participant Painel as React
  Motorista->>App: E-mail e senha
  App->>Auth: signInWithPassword
  Auth-->>App: Sessão
  App->>SQL: Consultar perfil ativo e veículos (RLS)
  Motorista->>App: Vistoria, seis fotos e assinatura
  App->>SQL: frota_salvar_checklist
  SQL->>SQL: Validar conta, KM e estado do veículo
  SQL-->>App: Checklist salvo
  App-->>Motorista: PDF disponível para compartilhar
  Painel->>SQL: Consultas autenticadas e observação Realtime
  SQL-->>Painel: Indicadores, situação e inspeções
```

Saídas, retornos e despesas usam RPCs específicas. Índices únicos parciais evitam duas viagens abertas para o mesmo veículo ou motorista. O trigger de revisão bloqueia a abertura de viagem quando o próximo KM está vencido. O painel registra a conclusão de revisão atualizando o próximo KM no veículo, com condição para evitar sobrescrever uma alteração concorrente. Isso não cria histórico detalhado de serviços de oficina.

## Atualização e persistência

O painel observa tabelas com Realtime e consultas periódicas de 60 segundos, considerando a visibilidade da página. O aplicativo consulta a cada 15 segundos além do canal Realtime. O dashboard tem seu próprio carregamento paginado e atualização periódica. Esses mecanismos dependem de conectividade e não representam sincronização offline completa.

O checklist mantém rascunho local por meio de `useChecklistDraft.js`. A sessão nativa usa AsyncStorage; na web, a persistência é gerenciada pelo cliente Supabase no navegador. Fotos comprimidas e assinatura são enviadas como data URLs e armazenadas em JSON/texto no PostgreSQL. O painel busca fotos sob demanda, separadas da listagem. O bucket privado `frota-arquivos` tem políticas SQL, porém não há upload ativo dos checklists para ele.

## Controle de acesso

O painel exige perfil administrador ativo; o aplicativo aceita conta ativa. RLS e RPCs revalidam autorização no banco, independentemente dos botões visíveis. Perfis novos são criados inativos e como motorista pelo trigger do Auth. Administradores têm acesso amplo às tabelas; motoristas leem veículos ativos e o próprio histórico.

A função `supabase/functions/gerenciar-usuarios` valida o Bearer token com `auth.getUser`, verifica administrador ativo e usa Auth Admin no servidor para criar/excluir contas. `verify_jwt = false` delega a verificação ao handler; não significa acesso anônimo permitido pelo código. A edição de perfil usa a sessão do solicitante e RLS. Nenhuma chave administrativa deve entrar no bundle web/mobile.

## Código histórico e distribuição

O antigo `frota-app/app.js`, fora da entrada ativa, foi preservado integralmente em `docs/historical/firebase-app.js.txt`. Firebase foi removido dos manifests na etapa 2. `database/001_schema_postgres.sql` e `ANALISE_E_MIGRACAO.md` documentam uma proposta anterior de PostgreSQL/API e não descrevem a conexão ativa. Foram preservados por rastreabilidade.

Expo e módulos nativos receberam patches dentro do SDK 57; React 19.2.3 e React Native 0.86.3 do aplicativo foram mantidos. Uma nova build nativa/runtime compatível precisa ser validada antes de distribuir atualizações. A exportação Android/Hermes desta etapa não é um APK homologado.

Os workflows de distribuição usam exclusivamente execução manual, na `main`, com confirmação textual `PUBLICAR_OTA` ou `PUBLICAR_APK`. Push, merge ou commit documental não publica artefatos. Não foram alterados canais, projeto EAS, credenciais ou configurações remotas. Consulte [ATUALIZACOES.md](../frota-app/ATUALIZACOES.md).
