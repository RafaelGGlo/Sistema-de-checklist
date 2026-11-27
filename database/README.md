# Scripts do banco de dados

O projeto ativo usa Supabase/PostgreSQL. Consulte o [modelo e catálogo SQL](../docs/DATABASE.md) e a [instalação](../docs/INSTALLATION.md).

Em **projeto Supabase novo e vazio**, execute `novo_supabase_completo.sql` uma vez. Não execute junto com os numerados. A alternativa legada é `002 → 003 → 004`; o `003` foi reconstituído com as operações atuais na etapa 2.

Fontes das operações: `006`, `007`, `008`, `009` e `015`, já incluídas nas duas entradas. Para validar sua correspondência: `node scripts/gerar-sql.mjs --check` na raiz. Não executar cargas de apresentação para instalar o banco.

Scripts `010` a `014` e `carga_inicial_leve.sql` manipulam dados de demonstração/apresentação e não são necessários à instalação. Exigem revisão do conteúdo/alvo. `001_schema_postgres.sql` e `ANALISE_E_MIGRACAO.md` representam arquitetura histórica.

`tests/novo-supabase.mjs` valida o instalador em PostgreSQL local em memória com schemas simulados. Nenhum SQL foi aplicado à base online nesta organização.
