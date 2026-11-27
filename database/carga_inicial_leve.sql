-- Carga pequena para o NOVO Supabase, apos novo_supabase_completo.sql.
-- 3 caminhoes ficticios; sem fotos, assinaturas ou historico de viagens.
-- Pode repetir: nao duplica placas nem sobrescreve veiculos existentes.
BEGIN;
INSERT INTO public.veiculos
  (nome, placa, tipo, ano, intervalo_revisao, ultimo_km, proxima_revisao_km, status)
VALUES
  ('Mercedes-Benz Atego 1719', 'FRT1A01', 'Caminhão', 2021, 30000, 120000, 150000, 'Liberado'),
  ('Volkswagen Delivery 11.180', 'FRT1A02', 'Caminhão', 2022, 30000, 85000, 110000, 'Liberado'),
  ('Volvo VM 270', 'FRT1A03', 'Caminhão', 2020, 30000, 200000, 225000, 'Liberado')
ON CONFLICT (placa) DO NOTHING;
COMMIT;

-- Uso e tamanho real do banco apos a carga (nao inclui arquivos do Storage).
SELECT pg_size_pretty(pg_database_size(current_database())) AS tamanho_banco;
SELECT relname AS tabela, pg_size_pretty(pg_total_relation_size(relid)) AS tamanho
FROM pg_catalog.pg_statio_user_tables
WHERE schemaname = 'public'
  AND relname IN ('usuarios','veiculos','viagens','checklists','abastecimentos','pedagios')
ORDER BY relname;
