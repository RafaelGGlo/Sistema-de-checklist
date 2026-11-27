# Banco de dados

## Instalação

O código ativo usa Supabase/PostgreSQL. Para **um projeto Supabase novo e vazio**, use `database/novo_supabase_completo.sql` uma vez. Esse arquivo já existia localmente antes da organização e reúne estrutura, políticas e funções. Foi validado com `database/tests/novo-supabase.mjs` em PGlite com Auth/Storage simulados, sem conexão ao banco online.

O instalador contém `BEGIN/COMMIT`, não importa contas ou dados e recusa tabelas existentes. Não é migração incremental. Não execute junto com os scripts numerados nem sobre produção. O arquivo `003_supabase_operacoes.sql`, antes vazio, foi reconstituído na etapa 2 a partir das mesmas funções atuais, sem criar regras novas.

### Ordem reproduzível

Escolha **uma** entrada para ambiente limpo:

1. **Completa, preferencial:** execute apenas `novo_supabase_completo.sql` uma vez. Cria tabelas, índices, perfil do Auth, políticas RLS/Storage, funções e trigger de revisão.
2. **Compatibilidade legada:** execute `002_supabase.sql` → `003_supabase_operacoes.sql` → `004_corrigir_exclusao_usuarios.sql`. `002` exige base vazia; `003` reúne operações atuais e pode ser repetido; `004` mantém os ajustes históricos de exclusão. Não reaplique `002`.

O `003` agrega `006 → 007 → 008 → 009 → 015`, nessa ordem. `007` cria campos adicionais de despesas; `015` fornece funções administrativas usadas pelos clientes e depende da função de liberação de `007`. Os arquivos `006` a `009` e `015` são fontes de manutenção, já incluídas nas duas entradas. Não há necessidade de reaplicá-los depois do instalador.

`scripts/gerar-sql.mjs` gera ambas as entradas a partir dessas fontes e de `002`. Execute `node scripts/gerar-sql.mjs --check` para detectar divergências, ou sem `--check` para regenerar após uma alteração revisada. O gerador remove apenas delimitadores transacionais externos e notificações duplicadas; cada instalador é transacional. Não acessa nenhum banco.

O teste antigo de operações permanece com todas as assertions originais e passou após a reconstrução do `003`. Os dez testes SQL passaram em PGlite. Isso valida a instalação local simulada e não autoriza aplicar mudanças sobre uma base existente de produção.

## Modelo de dados

```mermaid
erDiagram
  AUTH_USERS ||--o| USUARIOS : "id"
  USUARIOS o|--o{ VEICULOS : "motorista_atual_id"
  USUARIOS o|--o{ VIAGENS : "motorista_id"
  USUARIOS o|--o{ CHECKLISTS : "motorista_id"
  USUARIOS o|--o{ ABASTECIMENTOS : "motorista_id"
  USUARIOS o|--o{ PEDAGIOS : "motorista_id"
  VEICULOS ||--o{ VIAGENS : "veiculo_id"
  VEICULOS ||--o{ CHECKLISTS : "veiculo_id"
  VEICULOS ||--o{ ABASTECIMENTOS : "veiculo_id"
  VEICULOS ||--o{ PEDAGIOS : "veiculo_id"
  VIAGENS o|--o{ ABASTECIMENTOS : "viagem_id"
  VIAGENS o|--o{ PEDAGIOS : "viagem_id"
```

O diagrama representa as chaves estrangeiras, inclusive vínculos opcionais. Não há FK direta entre checklist e viagem.

| Tabela | Campos e finalidade |
|---|---|
| `usuarios` | UUID do Auth, nome, e-mail, perfil, ativo e criação |
| `veiculos` | ID texto, nome, placa única, tipo, ano, foto, KM, intervalo/próxima revisão, estado e motorista atual |
| `viagens` | Veículo, motorista, nomes históricos, destino, saída/retorno, KM inicial/final, status; `km_percorrido` gerado |
| `checklists` | Veículo, motorista, KM, próxima revisão, status, data, observação, itens/fotos JSON e assinatura |
| `abastecimentos` | Veículo, viagem opcional, motorista, litros, valor, data; extensões incluem KM e posto |
| `pedagios` | Veículo, viagem opcional, motorista, valor e data; extensão inclui local |

Vínculos de veículo e viagem usam restrições para preservar histórico. Na exclusão de uma conta, referências de motorista podem ficar nulas e nomes históricos permanecem. Há checks para KM não negativo, datas coerentes e valores positivos; índices parciais limitam a uma viagem ativa por veículo/motorista. Fotos e assinaturas podem identificar pessoas e devem permanecer privadas.

## Políticas, funções e triggers

RLS está habilitada nas seis tabelas. Administrador ativo tem acesso amplo; o usuário lê seu perfil, motoristas ativos leem veículos ativos e apenas seu histórico. A escrita operacional de motoristas ocorre por RPC. Helpers `frota_admin` e `frota_ativo` consultam o perfil; metadata do cadastro não concede privilégio administrativo.

| Função ou trigger | Responsabilidade |
|---|---|
| `frota_criar_perfil` / `frota_novo_usuario` | Criar perfil inativo após cadastro no Auth |
| `frota_salvar_checklist` | Validar e persistir inspeção, atualizar estado/KM |
| `frota_iniciar_viagem`, `frota_finalizar_viagem` | Operações do motorista com validações e transações |
| `frota_registrar_despesa` | Abastecimento ou pedágio do motorista |
| `frota_painel_iniciar_viagem`, `frota_painel_finalizar_viagem`, `frota_painel_registrar_despesa`, `frota_painel_liberar_veiculo` | Operações administrativas |
| `frota_liberar_veiculo`, `frota_arquivar_veiculo` | Administração do veículo |
| `frota_validar_saida_revisao` / `frota_bloquear_saida_revisao` | Bloquear saída com avaria/manutenção ou revisão vencida |

Funções privilegiadas usam `SECURITY DEFINER`, `search_path` restrito e validação da conta conforme o SQL. Permissões EXECUTE são delimitadas por role. O bucket privado `frota-arquivos` aceita JPEG/PNG/WebP até 10 MiB, com pasta por UID e acesso administrativo; o fluxo atual grava imagens no banco. A publicação Realtime inclui veículos e registros operacionais quando disponível no ambiente.

## Catálogo SQL

Nomes foram preservados por serem referenciados em documentos e testes. Não há ferramenta que aplique automaticamente todos os números como migrations.

| Arquivo em `database/` | Classificação |
|---|---|
| `novo_supabase_completo.sql` | Instalador completo para base nova |
| `001_schema_postgres.sql` | Modelo histórico PostgreSQL/API própria; não combinar com Supabase |
| `002_supabase.sql` | Estrutura inicial; não inclui todas as operações |
| `003_supabase_operacoes.sql` | Operações atuais geradas para compatibilidade após `002`; antes estava vazio |
| `004_corrigir_exclusao_usuarios.sql` | Ajustes de vínculos na exclusão |
| `005_verificar_usuarios.sql` | Diagnóstico de contas/perfis |
| `006_corrigir_envio_checklist.sql` | RPC de checklist |
| `007_lancamentos_painel.sql` | RPCs e campos administrativos |
| `008_operacoes_motorista.sql` | RPCs do motorista |
| `009_bloqueio_revisao.sql` | Trigger de bloqueio por revisão/estado |
| `015_supabase_administracao.sql` | Funções de liberação/arquivamento extraídas integralmente do instalador preexistente |
| `010_demo_tcc_180_dias.sql` | Carga de demonstração com alterações de registros |
| `011_remover_marcacao_demo.sql`, `012_limpar_emails_exibidos.sql` | Transformações de dados demonstrativos; não são instalação |
| `013_apresentacao_tres_veiculos.sql`, `014_historico_tres_veiculos.sql` | Preparação e histórico de apresentação |
| `carga_inicial_leve.sql` | Carga de exemplos; revisar alvo e registros |
| `carga_painel_leve.mjs` | Script local acoplado a ambiente/conta específicos; ignorado para publicação |

As notas de migração Firebase são históricas. Para base existente, levantar scripts aplicados e planejar alterações revisadas em teste; não inferir o estado de produção pelos arquivos locais.
