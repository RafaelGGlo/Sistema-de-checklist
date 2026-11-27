BEGIN;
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

COMMIT;
