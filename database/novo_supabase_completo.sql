-- Instalacao completa em projeto Supabase NOVO E VAZIO. Executar uma vez; nao combinar com os numerados.
-- Gerado por node scripts/gerar-sql.mjs; editar os arquivos de origem.
BEGIN;

-- SECAO: 002_supabase.sql
-- SUPABASE: execute uma vez em projeto novo, sem executar o SQL Neon.

CREATE TABLE public.usuarios (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  nome text NOT NULL CHECK (btrim(nome) <> ''),
  email text,
  perfil text NOT NULL DEFAULT 'motorista' CHECK (perfil IN ('administrador', 'motorista')),
  ativo boolean NOT NULL DEFAULT false,
  criado_em timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX usuarios_email_unico ON public.usuarios(lower(email));
CREATE FUNCTION public.frota_criar_perfil() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  INSERT INTO public.usuarios(id, nome, email)
  VALUES (NEW.id, COALESCE(NULLIF(btrim(NEW.raw_user_meta_data ->> 'nome'), ''),
    NULLIF(split_part(NEW.email, '@', 1), ''), 'Motorista'), NEW.email);
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.frota_criar_perfil() FROM PUBLIC, anon, authenticated;
CREATE TRIGGER frota_novo_usuario AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE FUNCTION public.frota_criar_perfil();
INSERT INTO public.usuarios(id, nome, email)
SELECT id, COALESCE(NULLIF(btrim(raw_user_meta_data ->> 'nome'), ''),
  NULLIF(split_part(email, '@', 1), ''), 'Motorista'), email FROM auth.users;
CREATE FUNCTION public.frota_admin() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.usuarios
    WHERE id = auth.uid() AND ativo AND perfil = 'administrador');
$$;
CREATE FUNCTION public.frota_ativo() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.usuarios WHERE id = auth.uid() AND ativo);
$$;
REVOKE ALL ON FUNCTION public.frota_admin(), public.frota_ativo() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.frota_admin(), public.frota_ativo() TO authenticated;

CREATE TABLE public.veiculos (
  id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
  nome text NOT NULL CHECK (btrim(nome) <> ''),
  placa text NOT NULL CHECK (placa ~ '^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$'),
  tipo text NOT NULL,
  ano smallint CHECK (ano BETWEEN 1900 AND 2200),
  intervalo_revisao integer NOT NULL DEFAULT 30000 CHECK (intervalo_revisao > 0),
  proxima_revisao_km bigint CHECK (proxima_revisao_km >= 0),
  foto text,
  status text NOT NULL DEFAULT 'Liberado' CHECK (status IN ('Liberado', 'Em Trânsito', 'Avaria', 'Manutenção')),
  motorista_atual_id uuid REFERENCES public.usuarios(id) ON DELETE SET NULL,
  motorista_atual text,
  destino_atual text,
  hora_saida_atual timestamptz,
  ultimo_km bigint CHECK (ultimo_km >= 0),
  ultimo_motorista text,
  ultima_avaria text,
  ultima_atualizacao timestamptz,
  ativo boolean NOT NULL DEFAULT true,
  criado_em timestamptz NOT NULL DEFAULT now(),
  UNIQUE (placa)
);

CREATE TABLE public.viagens (
  id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
  veiculo_id text NOT NULL REFERENCES public.veiculos(id) ON DELETE RESTRICT,
  motorista_id uuid REFERENCES public.usuarios(id) ON DELETE SET NULL,
  motorista text NOT NULL,
  nome_veiculo text NOT NULL,
  placa text NOT NULL,
  destino text NOT NULL DEFAULT 'Em Rota',
  km_inicial bigint CHECK (km_inicial >= 0),
  km_final bigint CHECK (km_final >= 0),
  km_percorrido bigint GENERATED ALWAYS AS (km_final - km_inicial) STORED,
  saida_em timestamptz NOT NULL,
  retorno_em timestamptz,
  status text NOT NULL DEFAULT 'Em Andamento' CHECK (status IN ('Em Andamento', 'Finalizada')),
  criado_em timestamptz NOT NULL DEFAULT now(),
  CHECK (km_final IS NULL OR km_inicial IS NULL OR km_final >= km_inicial),
  CHECK (retorno_em IS NULL OR retorno_em >= saida_em),
  CHECK ((status = 'Em Andamento' AND retorno_em IS NULL) OR
         (status = 'Finalizada' AND retorno_em IS NOT NULL))
);
CREATE UNIQUE INDEX uma_viagem_ativa_por_veiculo ON public.viagens(veiculo_id) WHERE status = 'Em Andamento';
CREATE UNIQUE INDEX uma_viagem_ativa_por_motorista ON public.viagens(motorista_id) WHERE status = 'Em Andamento' AND motorista_id IS NOT NULL;
CREATE INDEX viagens_saida ON public.viagens(saida_em DESC);
CREATE INDEX viagens_veiculo ON public.viagens(veiculo_id, saida_em DESC);
CREATE INDEX viagens_motorista ON public.viagens(motorista_id, status);

CREATE TABLE public.checklists (
  id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
  veiculo_id text NOT NULL REFERENCES public.veiculos(id) ON DELETE RESTRICT,
  motorista_id uuid REFERENCES public.usuarios(id) ON DELETE SET NULL,
  motorista text NOT NULL,
  nome_veiculo text NOT NULL,
  placa text NOT NULL,
  km bigint NOT NULL CHECK (km >= 0),
  proxima_revisao_km bigint CHECK (proxima_revisao_km >= 0),
  status text NOT NULL CHECK (status IN ('Liberado', 'Avaria')),
  realizado_em timestamptz NOT NULL,
  obs_geral text,
  -- Preserva {label, valor, ok} e o campo obs da versao antiga.
  itens jsonb NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(itens) = 'array'),
  -- Chaves: painel, cabine, ldEsq, ldDir, traseira, frente.
  -- Aceita data URLs legadas; preferir chaves de arquivos em storage privado.
  fotos jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(fotos) = 'object'),
  assinatura text,
  criado_em timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX checklists_data ON public.checklists(realizado_em DESC);
CREATE INDEX checklists_veiculo_data ON public.checklists(veiculo_id, realizado_em DESC);
CREATE INDEX checklists_motorista ON public.checklists(motorista_id);

CREATE TABLE public.abastecimentos (
  id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
  veiculo_id text NOT NULL REFERENCES public.veiculos(id) ON DELETE RESTRICT,
  viagem_id text REFERENCES public.viagens(id) ON DELETE RESTRICT,
  motorista_id uuid REFERENCES public.usuarios(id) ON DELETE SET NULL,
  motorista text NOT NULL,
  nome_veiculo text NOT NULL,
  placa text NOT NULL,
  litros numeric(12,3) NOT NULL CHECK (litros > 0),
  valor_total numeric(14,2) NOT NULL CHECK (valor_total > 0),
  registrado_em timestamptz NOT NULL,
  criado_em timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX abastecimentos_data ON public.abastecimentos(registrado_em DESC);
CREATE INDEX abastecimentos_veiculo ON public.abastecimentos(veiculo_id);
CREATE INDEX abastecimentos_viagem ON public.abastecimentos(viagem_id);
CREATE INDEX abastecimentos_motorista ON public.abastecimentos(motorista_id);

CREATE TABLE public.pedagios (
  id text PRIMARY KEY DEFAULT gen_random_uuid()::text,
  veiculo_id text NOT NULL REFERENCES public.veiculos(id) ON DELETE RESTRICT,
  viagem_id text REFERENCES public.viagens(id) ON DELETE RESTRICT,
  motorista_id uuid REFERENCES public.usuarios(id) ON DELETE SET NULL,
  motorista text NOT NULL,
  nome_veiculo text NOT NULL,
  placa text NOT NULL,
  valor numeric(14,2) NOT NULL CHECK (valor > 0),
  registrado_em timestamptz NOT NULL,
  criado_em timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX pedagios_data ON public.pedagios(registrado_em DESC);
CREATE INDEX pedagios_veiculo ON public.pedagios(veiculo_id);
CREATE INDEX pedagios_viagem ON public.pedagios(viagem_id);
CREATE INDEX pedagios_motorista ON public.pedagios(motorista_id);

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['usuarios','veiculos','viagens','checklists','abastecimentos','pedagios'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM PUBLIC, anon, authenticated', t);
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.%I TO authenticated', t);
    EXECUTE format('CREATE POLICY frota_admin_total ON public.%I FOR ALL TO authenticated USING ((SELECT public.frota_admin())) WITH CHECK ((SELECT public.frota_admin()))', t);
  END LOOP;
END;
$$;
CREATE POLICY frota_perfil_proprio ON public.usuarios FOR SELECT TO authenticated
USING (id = (SELECT auth.uid()));
CREATE POLICY frota_veiculos_leitura ON public.veiculos FOR SELECT TO authenticated
USING ((SELECT public.frota_ativo()) AND ativo);
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['viagens','checklists','abastecimentos','pedagios'] LOOP
    EXECUTE format('CREATE POLICY frota_historico_proprio ON public.%I FOR SELECT TO authenticated USING ((SELECT public.frota_ativo()) AND motorista_id = (SELECT auth.uid()))', t);
  END LOOP;
END;
$$;
-- Escritas dos motoristas: implementar RPC/Edge Function autenticada na integracao.
-- Nao permitir UPDATE irrestrito do veiculo pelo motorista.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('frota-arquivos', 'frota-arquivos', false, 10485760,
  ARRAY['image/jpeg', 'image/png', 'image/webp']);
-- Caminho: UID/nome-unico.jpg. Arquivos privados.
CREATE POLICY frota_arquivos_ler ON storage.objects FOR SELECT TO authenticated
USING (bucket_id = 'frota-arquivos' AND
  ((SELECT public.frota_admin()) OR ((SELECT public.frota_ativo()) AND
   (storage.foldername(name))[1] = (SELECT auth.uid())::text)));
CREATE POLICY frota_arquivos_enviar ON storage.objects FOR INSERT TO authenticated
WITH CHECK (bucket_id = 'frota-arquivos' AND (SELECT public.frota_ativo()) AND
  (storage.foldername(name))[1] = (SELECT auth.uid())::text);
CREATE POLICY frota_arquivos_admin_alterar ON storage.objects FOR UPDATE TO authenticated
USING (bucket_id = 'frota-arquivos' AND (SELECT public.frota_admin()))
WITH CHECK (bucket_id = 'frota-arquivos' AND (SELECT public.frota_admin()));
CREATE POLICY frota_arquivos_admin_excluir ON storage.objects FOR DELETE TO authenticated
USING (bucket_id = 'frota-arquivos' AND (SELECT public.frota_admin()));
DO $$
DECLARE t text;
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    FOREACH t IN ARRAY ARRAY['veiculos','viagens','checklists','abastecimentos','pedagios'] LOOP
      IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime'
        AND schemaname = 'public' AND tablename = t) THEN
        EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', t);
      END IF;
    END LOOP;
  END IF;
END;
$$;

-- SECAO: 006_corrigir_envio_checklist.sql
-- Instala a RPC usada pelo APK atual. Pode ser repetido sem apagar dados.

CREATE OR REPLACE FUNCTION public.frota_salvar_checklist(p_dados jsonb)
RETURNS public.checklists
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  usuario public.usuarios%ROWTYPE;
  veiculo public.veiculos%ROWTYPE;
  registro public.checklists%ROWTYPE;
  km_atual bigint;
  revisao bigint;
  situacao text;
  avarias text;
BEGIN
  SELECT * INTO usuario FROM public.usuarios WHERE id = auth.uid() AND ativo;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Conta inativa ou sessão expirada. Entre novamente.' USING ERRCODE = '42501';
  END IF;
  IF jsonb_typeof(p_dados) IS DISTINCT FROM 'object' THEN
    RAISE EXCEPTION 'Checklist inválido.' USING ERRCODE = '22023';
  END IF;
  IF COALESCE(p_dados->>'km', '') !~ '^[0-9]{1,15}$' THEN
    RAISE EXCEPTION 'Informe um KM válido.' USING ERRCODE = '22023';
  END IF;
  km_atual := (p_dados->>'km')::bigint;
  IF COALESCE(p_dados->>'proximaRevisaoKm', '') NOT IN ('', '-') THEN
    IF (p_dados->>'proximaRevisaoKm') !~ '^[0-9]{1,15}$' THEN
      RAISE EXCEPTION 'Informe um KM de revisão válido.' USING ERRCODE = '22023';
    END IF;
    revisao := (p_dados->>'proximaRevisaoKm')::bigint;
  END IF;
  IF jsonb_typeof(p_dados->'itens') IS DISTINCT FROM 'array' THEN
    RAISE EXCEPTION 'Confira os 16 itens do checklist.' USING ERRCODE = '22023';
  END IF;
  IF jsonb_array_length(p_dados->'itens') <> 16 THEN
    RAISE EXCEPTION 'Confira os 16 itens do checklist.' USING ERRCODE = '22023';
  END IF;
  IF EXISTS (SELECT 1 FROM jsonb_array_elements(p_dados->'itens') i
    WHERE jsonb_typeof(i) IS DISTINCT FROM 'object'
      OR COALESCE(btrim(i->>'label'), '') = ''
      OR COALESCE(btrim(i->>'valor'), '') = ''
      OR jsonb_typeof(i->'ok') IS DISTINCT FROM 'boolean') THEN
    RAISE EXCEPTION 'Existem avaliações inválidas no checklist.' USING ERRCODE = '22023';
  END IF;
  IF COALESCE(p_dados->>'assinatura', '') !~ '^data:image/png;base64,[A-Za-z0-9+/=\s]+$' THEN
    RAISE EXCEPTION 'Registre sua assinatura antes de enviar.' USING ERRCODE = '22023';
  END IF;
  IF jsonb_typeof(p_dados->'fotos') IS DISTINCT FROM 'object' THEN
    RAISE EXCEPTION 'Fotos inválidas.' USING ERRCODE = '22023';
  END IF;
  SELECT * INTO veiculo FROM public.veiculos
    WHERE id = p_dados->>'veiculoId' AND ativo FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Veículo indisponível.' USING ERRCODE = '22023';
  END IF;
  IF veiculo.motorista_atual_id IS NOT NULL AND veiculo.motorista_atual_id <> usuario.id
     AND usuario.perfil <> 'administrador' THEN
    RAISE EXCEPTION 'Veículo em uso por outro motorista.' USING ERRCODE = '42501';
  END IF;
  IF km_atual < COALESCE(veiculo.ultimo_km, 0) THEN
    RAISE EXCEPTION 'O KM informado é inferior ao último registrado.' USING ERRCODE = '22023';
  END IF;
  -- Calcula avarias pelas avaliações; ignora status e identidade enviados pelo cliente.
  SELECT string_agg(i->>'label', ', ') INTO avarias
    FROM jsonb_array_elements(p_dados->'itens') i
    WHERE i->>'ok' = 'false' OR i->>'valor' IN ('RUIM', 'DEFEITO', 'NAO')
       OR i->>'valor' LIKE 'QUEIMADO%';
  situacao := CASE WHEN avarias IS NULL THEN 'Liberado' ELSE 'Avaria' END;
  INSERT INTO public.checklists(veiculo_id, motorista_id, motorista, nome_veiculo, placa,
    km, proxima_revisao_km, status, realizado_em, obs_geral, itens, fotos, assinatura)
  VALUES (veiculo.id, usuario.id, usuario.nome, veiculo.nome, veiculo.placa,
    km_atual, revisao, situacao, now(), p_dados->>'obsGeral',
    p_dados->'itens', p_dados->'fotos', p_dados->>'assinatura') RETURNING * INTO registro;
  UPDATE public.veiculos SET ultimo_km = km_atual,
    proxima_revisao_km = COALESCE(revisao, proxima_revisao_km),
    ultimo_motorista = usuario.nome, ultima_atualizacao = now(),
    ultima_avaria = COALESCE(avarias, ultima_avaria),
    status = CASE WHEN status IN ('Em Trânsito', 'Manutenção') THEN status
      WHEN status = 'Avaria' OR situacao = 'Avaria' THEN 'Avaria' ELSE 'Liberado' END
    WHERE id = veiculo.id;
  RETURN registro;
END;
$$;
REVOKE ALL ON FUNCTION public.frota_salvar_checklist(jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.frota_salvar_checklist(jsonb) TO authenticated;

-- SECAO: 007_lancamentos_painel.sql
-- Ações do painel administrativo. Repetível; preserva o histórico existente.

ALTER TABLE public.abastecimentos ADD COLUMN IF NOT EXISTS km bigint CHECK (km >= 0);
ALTER TABLE public.abastecimentos ADD COLUMN IF NOT EXISTS posto text;
ALTER TABLE public.pedagios ADD COLUMN IF NOT EXISTS local text;

CREATE OR REPLACE FUNCTION public.frota_painel_iniciar_viagem(
  p_veiculo_id text, p_motorista_id uuid, p_destino text, p_km_inicial bigint
) RETURNS public.viagens LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE v public.veiculos; m public.usuarios; registro public.viagens;
BEGIN
  IF NOT public.frota_admin() THEN RAISE EXCEPTION 'Acesso exclusivo de administrador.' USING ERRCODE = '42501'; END IF;
  SELECT * INTO m FROM public.usuarios WHERE id = p_motorista_id AND ativo FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Selecione um motorista ativo.'; END IF;
  SELECT * INTO v FROM public.veiculos WHERE id = p_veiculo_id AND ativo FOR UPDATE;
  IF NOT FOUND OR v.status <> 'Liberado' THEN RAISE EXCEPTION 'Veículo indisponível. Libere as avarias antes de registrar a saída.'; END IF;
  IF EXISTS (SELECT 1 FROM public.viagens WHERE status = 'Em Andamento' AND (veiculo_id = v.id OR motorista_id = m.id)) THEN
    RAISE EXCEPTION 'Veículo ou motorista já possui viagem em andamento.';
  END IF;
  IF p_km_inicial IS NULL OR p_km_inicial < COALESCE(v.ultimo_km, 0) THEN RAISE EXCEPTION 'KM inicial inferior ao último registrado.'; END IF;
  IF COALESCE(btrim(p_destino), '') = '' THEN RAISE EXCEPTION 'Informe o destino.'; END IF;
  INSERT INTO public.viagens(veiculo_id, motorista_id, motorista, nome_veiculo, placa, destino, km_inicial, saida_em)
  VALUES(v.id, m.id, m.nome, v.nome, v.placa, btrim(p_destino), p_km_inicial, now()) RETURNING * INTO registro;
  UPDATE public.veiculos SET status = 'Em Trânsito', motorista_atual_id = m.id, motorista_atual = m.nome,
    destino_atual = btrim(p_destino), hora_saida_atual = registro.saida_em,
    ultimo_km = p_km_inicial, ultimo_motorista = m.nome, ultima_atualizacao = now() WHERE id = v.id;
  RETURN registro;
END;
$$;

CREATE OR REPLACE FUNCTION public.frota_painel_finalizar_viagem(p_viagem_id text, p_km_final bigint)
RETURNS public.viagens LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE v public.veiculos; t public.viagens; c public.checklists;
BEGIN
  IF NOT public.frota_admin() THEN RAISE EXCEPTION 'Acesso exclusivo de administrador.' USING ERRCODE = '42501'; END IF;
  -- Mesma ordem de bloqueio do cadastro: motorista, veículo, viagem.
  SELECT * INTO t FROM public.viagens WHERE id = p_viagem_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Viagem não encontrada.'; END IF;
  PERFORM 1 FROM public.usuarios WHERE id = t.motorista_id FOR UPDATE;
  SELECT * INTO v FROM public.veiculos WHERE id = t.veiculo_id FOR UPDATE;
  SELECT * INTO t FROM public.viagens WHERE id = p_viagem_id FOR UPDATE;
  IF t.status <> 'Em Andamento' THEN RAISE EXCEPTION 'Esta viagem já foi finalizada.'; END IF;
  IF p_km_final IS NULL OR p_km_final < greatest(COALESCE(t.km_inicial, 0), COALESCE(v.ultimo_km, 0)) THEN
    RAISE EXCEPTION 'KM final inferior ao último registrado.';
  END IF;
  SELECT * INTO c FROM public.checklists WHERE veiculo_id = v.id ORDER BY realizado_em DESC LIMIT 1;
  UPDATE public.viagens SET km_final = p_km_final, retorno_em = now(), status = 'Finalizada' WHERE id = t.id RETURNING * INTO t;
  UPDATE public.veiculos SET status = CASE WHEN v.status = 'Manutenção' THEN 'Manutenção'
    WHEN v.status = 'Avaria' OR (c.status = 'Avaria' AND c.realizado_em >= t.saida_em) THEN 'Avaria' ELSE 'Liberado' END,
    ultimo_km = p_km_final, ultimo_motorista = t.motorista, ultima_atualizacao = now(),
    motorista_atual_id = NULL, motorista_atual = NULL, destino_atual = NULL, hora_saida_atual = NULL WHERE id = v.id;
  RETURN t;
END;
$$;

CREATE OR REPLACE FUNCTION public.frota_painel_registrar_despesa(
  p_veiculo_id text, p_motorista_id uuid, p_tipo text, p_valor numeric,
  p_registrado_em timestamptz, p_litros numeric DEFAULT NULL, p_km bigint DEFAULT NULL,
  p_local text DEFAULT NULL, p_viagem_id text DEFAULT NULL
) RETURNS text LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE v public.veiculos; m public.usuarios; registro_id text;
BEGIN
  IF NOT public.frota_admin() THEN RAISE EXCEPTION 'Acesso exclusivo de administrador.' USING ERRCODE = '42501'; END IF;
  SELECT * INTO v FROM public.veiculos WHERE id = p_veiculo_id AND ativo;
  IF NOT FOUND THEN RAISE EXCEPTION 'Selecione um veículo ativo.'; END IF;
  SELECT * INTO m FROM public.usuarios WHERE id = p_motorista_id AND ativo;
  IF NOT FOUND THEN RAISE EXCEPTION 'Selecione um motorista ativo.'; END IF;
  IF p_viagem_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.viagens WHERE id = p_viagem_id AND veiculo_id = v.id AND motorista_id = m.id) THEN
    RAISE EXCEPTION 'A viagem não pertence ao veículo e motorista selecionados.';
  END IF;
  IF p_valor IS NULL OR p_valor <= 0 OR p_valor::text IN ('NaN','Infinity','-Infinity') THEN RAISE EXCEPTION 'Informe um valor positivo.'; END IF;
  IF p_registrado_em IS NULL OR NOT isfinite(p_registrado_em) THEN RAISE EXCEPTION 'Informe a data do lançamento.'; END IF;
  IF p_km < 0 THEN RAISE EXCEPTION 'KM inválido.'; END IF;
  IF p_tipo = 'abastecimento' THEN
    IF p_litros IS NULL OR p_litros <= 0 OR p_litros::text IN ('NaN','Infinity','-Infinity') THEN RAISE EXCEPTION 'Informe os litros abastecidos.'; END IF;
    INSERT INTO public.abastecimentos(veiculo_id, motorista_id, motorista, nome_veiculo, placa, viagem_id, litros, valor_total, registrado_em, km, posto)
    VALUES(v.id, m.id, m.nome, v.nome, v.placa, p_viagem_id, p_litros, p_valor, p_registrado_em, p_km, nullif(btrim(p_local), '')) RETURNING id INTO registro_id;
  ELSIF p_tipo = 'pedagio' THEN
    INSERT INTO public.pedagios(veiculo_id, motorista_id, motorista, nome_veiculo, placa, viagem_id, valor, registrado_em, local)
    VALUES(v.id, m.id, m.nome, v.nome, v.placa, p_viagem_id, p_valor, p_registrado_em, nullif(btrim(p_local), '')) RETURNING id INTO registro_id;
  ELSE RAISE EXCEPTION 'Tipo de despesa inválido.';
  END IF;
  RETURN registro_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.frota_painel_liberar_veiculo(p_veiculo_id text)
RETURNS void LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE v public.veiculos;
BEGIN
  IF NOT public.frota_admin() THEN RAISE EXCEPTION 'Acesso exclusivo de administrador.' USING ERRCODE = '42501'; END IF;
  SELECT * INTO v FROM public.veiculos WHERE id = p_veiculo_id AND ativo FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Veículo não encontrado.'; END IF;
  IF v.status = 'Em Trânsito' OR EXISTS (SELECT 1 FROM public.viagens WHERE veiculo_id = v.id AND status = 'Em Andamento') THEN
    RAISE EXCEPTION 'Registre o retorno da viagem com o KM final antes de liberar o veículo.';
  END IF;
  UPDATE public.veiculos SET status = 'Liberado', ultima_avaria = NULL, ultima_atualizacao = now() WHERE id = v.id;
END;
$$;

REVOKE ALL ON FUNCTION public.frota_painel_liberar_veiculo(text), public.frota_painel_iniciar_viagem(text,uuid,text,bigint),
  public.frota_painel_finalizar_viagem(text,bigint),
  public.frota_painel_registrar_despesa(text,uuid,text,numeric,timestamptz,numeric,bigint,text,text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.frota_painel_liberar_veiculo(text), public.frota_painel_iniciar_viagem(text,uuid,text,bigint),
  public.frota_painel_finalizar_viagem(text,bigint),
  public.frota_painel_registrar_despesa(text,uuid,text,numeric,timestamptz,numeric,bigint,text,text) TO authenticated;

-- SECAO: 008_operacoes_motorista.sql
-- Operações chamadas pelo aplicativo atual do motorista. Repetível, sem apagar dados.

CREATE OR REPLACE FUNCTION public.frota_iniciar_viagem(p_veiculo_id text)
RETURNS public.viagens LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE u public.usuarios; v public.veiculos; registro public.viagens;
BEGIN
  SELECT * INTO u FROM public.usuarios WHERE id = auth.uid() AND ativo FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Conta inativa ou sessão expirada.' USING ERRCODE = '42501'; END IF;
  IF EXISTS (SELECT 1 FROM public.viagens WHERE motorista_id = u.id AND status = 'Em Andamento') THEN
    RAISE EXCEPTION 'Você já possui uma viagem em andamento.';
  END IF;
  SELECT * INTO v FROM public.veiculos WHERE id = p_veiculo_id AND ativo FOR UPDATE;
  IF NOT FOUND OR v.status <> 'Liberado' OR EXISTS (SELECT 1 FROM public.viagens WHERE veiculo_id = p_veiculo_id AND status = 'Em Andamento') THEN
    RAISE EXCEPTION 'Veículo indisponível. Atualize a lista e confira as avarias no painel.';
  END IF;
  IF v.ultimo_km IS NULL THEN RAISE EXCEPTION 'Registre o KM do veículo no checklist antes de iniciar a viagem.'; END IF;
  INSERT INTO public.viagens(veiculo_id, motorista_id, motorista, nome_veiculo, placa, destino, km_inicial, saida_em)
  VALUES(v.id, u.id, u.nome, v.nome, v.placa, 'Em Rota', v.ultimo_km, now()) RETURNING * INTO registro;
  UPDATE public.veiculos SET status = 'Em Trânsito', motorista_atual_id = u.id, motorista_atual = u.nome,
    destino_atual = registro.destino, hora_saida_atual = registro.saida_em,
    ultimo_motorista = u.nome, ultima_atualizacao = now() WHERE id = v.id;
  RETURN registro;
END;
$$;

CREATE OR REPLACE FUNCTION public.frota_finalizar_viagem(p_viagem_id text, p_km_final bigint)
RETURNS public.viagens LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE u public.usuarios; v public.veiculos; t public.viagens; c public.checklists;
BEGIN
  SELECT * INTO u FROM public.usuarios WHERE id = auth.uid() AND ativo FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Conta inativa ou sessão expirada.' USING ERRCODE = '42501'; END IF;
  SELECT * INTO t FROM public.viagens WHERE id = p_viagem_id AND motorista_id = u.id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Viagem não encontrada ou não autorizada.' USING ERRCODE = '42501'; END IF;
  SELECT * INTO v FROM public.veiculos WHERE id = t.veiculo_id FOR UPDATE;
  SELECT * INTO t FROM public.viagens WHERE id = p_viagem_id FOR UPDATE;
  IF t.status <> 'Em Andamento' THEN RAISE EXCEPTION 'Esta viagem já foi finalizada.'; END IF;
  IF p_km_final IS NULL OR p_km_final < greatest(COALESCE(t.km_inicial, 0), COALESCE(v.ultimo_km, 0)) THEN
    RAISE EXCEPTION 'KM final inferior ao último registrado.';
  END IF;
  SELECT * INTO c FROM public.checklists WHERE veiculo_id = v.id ORDER BY realizado_em DESC LIMIT 1;
  UPDATE public.viagens SET km_final = p_km_final, retorno_em = now(), status = 'Finalizada' WHERE id = t.id RETURNING * INTO t;
  UPDATE public.veiculos SET status = CASE WHEN v.status = 'Manutenção' THEN 'Manutenção'
    WHEN v.status = 'Avaria' OR (c.status = 'Avaria' AND c.realizado_em >= t.saida_em) THEN 'Avaria' ELSE 'Liberado' END,
    ultimo_km = p_km_final, ultimo_motorista = u.nome, ultima_atualizacao = now(),
    motorista_atual_id = NULL, motorista_atual = NULL, destino_atual = NULL, hora_saida_atual = NULL WHERE id = v.id;
  RETURN t;
END;
$$;

CREATE OR REPLACE FUNCTION public.frota_registrar_despesa(
  p_viagem_id text, p_tipo text, p_valor numeric, p_litros numeric DEFAULT NULL
) RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE u public.usuarios; t public.viagens; registro_id text;
BEGIN
  SELECT * INTO u FROM public.usuarios WHERE id = auth.uid() AND ativo FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Conta inativa ou sessão expirada.' USING ERRCODE = '42501'; END IF;
  SELECT * INTO t FROM public.viagens WHERE id = p_viagem_id AND motorista_id = u.id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Viagem não encontrada ou não autorizada.' USING ERRCODE = '42501'; END IF;
  IF t.status <> 'Em Andamento' THEN RAISE EXCEPTION 'A viagem já foi finalizada. Solicite o lançamento pelo painel.'; END IF;
  IF p_valor IS NULL OR p_valor <= 0 OR p_valor::text IN ('NaN','Infinity','-Infinity') THEN RAISE EXCEPTION 'Informe um valor positivo.'; END IF;
  IF p_tipo = 'abastecimento' THEN
    IF p_litros IS NULL OR p_litros <= 0 OR p_litros::text IN ('NaN','Infinity','-Infinity') THEN RAISE EXCEPTION 'Informe uma quantidade positiva de litros.'; END IF;
    INSERT INTO public.abastecimentos(veiculo_id, motorista_id, motorista, nome_veiculo, placa, viagem_id, litros, valor_total, registrado_em)
    VALUES(t.veiculo_id, u.id, u.nome, t.nome_veiculo, t.placa, t.id, p_litros, p_valor, now()) RETURNING id INTO registro_id;
  ELSIF p_tipo = 'pedagio' THEN
    INSERT INTO public.pedagios(veiculo_id, motorista_id, motorista, nome_veiculo, placa, viagem_id, valor, registrado_em)
    VALUES(t.veiculo_id, u.id, u.nome, t.nome_veiculo, t.placa, t.id, p_valor, now()) RETURNING id INTO registro_id;
  ELSE RAISE EXCEPTION 'Tipo de despesa inválido.';
  END IF;
  RETURN registro_id;
END;
$$;
REVOKE ALL ON FUNCTION public.frota_iniciar_viagem(text), public.frota_finalizar_viagem(text,bigint),
  public.frota_registrar_despesa(text,text,numeric,numeric) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.frota_iniciar_viagem(text), public.frota_finalizar_viagem(text,bigint),
  public.frota_registrar_despesa(text,text,numeric,numeric) TO authenticated;

-- SECAO: 009_bloqueio_revisao.sql
-- Impede saída com revisão vencida pelo painel, aplicativo e Data API.

CREATE OR REPLACE FUNCTION public.frota_validar_saida_revisao()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE v public.veiculos;
BEGIN
  IF NEW.status <> 'Em Andamento' THEN RETURN NEW; END IF;
  SELECT * INTO v FROM public.veiculos WHERE id = NEW.veiculo_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Veículo não encontrado.'; END IF;
  IF v.status IN ('Avaria', 'Manutenção') THEN
    RAISE EXCEPTION 'Saída bloqueada: veículo com avaria ou em manutenção. Resolva a pendência e solicite liberação.';
  END IF;
  IF v.proxima_revisao_km IS NOT NULL AND greatest(v.ultimo_km, NEW.km_inicial) >= v.proxima_revisao_km THEN
    RAISE EXCEPTION 'Saída bloqueada: troca de óleo/revisão vencida em % KM. Realize a manutenção e registre a próxima revisão antes de sair do pátio.', v.proxima_revisao_km;
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.frota_validar_saida_revisao() FROM PUBLIC, anon, authenticated;
CREATE OR REPLACE TRIGGER frota_bloquear_saida_revisao
BEFORE INSERT OR UPDATE OF status, veiculo_id, km_inicial ON public.viagens
FOR EACH ROW EXECUTE FUNCTION public.frota_validar_saida_revisao();

-- SECAO: 015_supabase_administracao.sql
-- Administracao incorporada da instalacao completa existente.
-- Fonte comum para as duas entradas de instalacao; nao remove registros.
CREATE OR REPLACE FUNCTION public.frota_liberar_veiculo(p_veiculo_id text)
RETURNS void LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  PERFORM public.frota_painel_liberar_veiculo(p_veiculo_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.frota_arquivar_veiculo(p_veiculo_id text)
RETURNS void LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE v public.veiculos;
BEGIN
  IF NOT public.frota_admin() THEN
    RAISE EXCEPTION 'Acesso exclusivo de administrador.' USING ERRCODE = '42501';
  END IF;
  SELECT * INTO v FROM public.veiculos WHERE id = p_veiculo_id AND ativo FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Veículo não encontrado ou já arquivado.'; END IF;
  IF v.status = 'Em Trânsito' OR EXISTS (
    SELECT 1 FROM public.viagens WHERE veiculo_id = v.id AND status = 'Em Andamento'
  ) THEN
    RAISE EXCEPTION 'Registre o retorno da viagem antes de arquivar o veículo.';
  END IF;
  UPDATE public.veiculos SET ativo = false, ultima_atualizacao = now() WHERE id = v.id;
END;
$$;
REVOKE ALL ON FUNCTION public.frota_liberar_veiculo(text), public.frota_arquivar_veiculo(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.frota_liberar_veiculo(text), public.frota_arquivar_veiculo(text) TO authenticated;

NOTIFY pgrst, 'reload schema';
COMMIT;
