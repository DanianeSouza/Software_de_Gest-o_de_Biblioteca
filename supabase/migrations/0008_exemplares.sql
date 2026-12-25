-- 0008_exemplares.sql
-- Exemplares de um livro: registar, retirar de circulação e voltar a pôr em
-- circulação (US9, RF-09, UC13).
-- Corre com as permissões de quem chama (security invoker): a RLS do 0003
-- garante que só um bibliotecário escreve em `exemplares` (CA-06.6).
-- Erros: 22023 = pedido inválido (a mensagem é para o utilizador) · 23503 = o livro
-- não existe · 42501 = sem permissão.
--
-- A passagem ao 1.º da lista de espera (RN-09.4, CA-09.8) é do WP#3: quando existir
-- a função das reservas, é chamada no fim de registar_exemplar e repor_exemplar.

-- Novo exemplar: o código é gerado pelo servidor (RN-09.1, CA-09.2) e começa Disponível
create or replace function public.registar_exemplar(
  p_isbn         text,
  p_conservacao  text default 'bom'
)
returns text
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_codigo text;
begin
  if p_conservacao is null or p_conservacao not in ('novo', 'bom', 'razoavel', 'mau') then
    raise exception 'Escolha o estado de conservação.' using errcode = '22023';
  end if;

  insert into public.exemplares (isbn, estado_conservacao)
  values (p_isbn, p_conservacao)
  returning codigo into v_codigo;

  return v_codigo;
end;
$$;

-- Retirar de circulação (RN-09.3, RN-09.5: um exemplar nunca se apaga).
-- Devolve o nº de reservas em espera que ficam sem exemplares em circulação (CA-09.9).
create or replace function public.retirar_exemplar(p_codigo text, p_motivo text)
returns int
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_isbn   text;
  v_estado text;
begin
  if nullif(trim(p_motivo), '') is null then
    raise exception 'Indique o motivo.' using errcode = '22023';
  end if;

  select isbn, estado_circulacao into v_isbn, v_estado
  from public.exemplares where codigo = p_codigo
  for update;  -- dois bibliotecários ao mesmo tempo não se atropelam

  if v_isbn is null then
    raise exception 'Exemplar não encontrado.' using errcode = '22023';
  elsif v_estado = 'emprestado' then
    raise exception 'Exemplar emprestado.' using errcode = '22023';  -- CA-09.4
  elsif v_estado = 'fora_circulacao' then
    raise exception 'O exemplar já está fora de circulação.' using errcode = '22023';
  end if;

  update public.exemplares
  set estado_circulacao = 'fora_circulacao', motivo_retirada = trim(p_motivo)
  where codigo = p_codigo;

  -- Ainda há outro exemplar em circulação? Então as reservas continuam a ser servidas.
  if exists (select 1 from public.exemplares
             where isbn = v_isbn and estado_circulacao <> 'fora_circulacao') then
    return 0;
  end if;
  return (select count(*)::int from public.reservas
          where isbn = v_isbn and estado = 'em_espera');
end;
$$;

-- Voltar a pôr em circulação, com o estado de conservação atualizado (RN-09.4, CA-09.7)
create or replace function public.repor_exemplar(p_codigo text, p_conservacao text)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_estado text;
begin
  if p_conservacao is null or p_conservacao not in ('novo', 'bom', 'razoavel', 'mau') then
    raise exception 'Escolha o estado de conservação.' using errcode = '22023';
  end if;

  select estado_circulacao into v_estado
  from public.exemplares where codigo = p_codigo
  for update;

  if v_estado is null then
    raise exception 'Exemplar não encontrado.' using errcode = '22023';
  elsif v_estado <> 'fora_circulacao' then
    raise exception 'O exemplar já está em circulação.' using errcode = '22023';
  end if;

  update public.exemplares
  set estado_circulacao = 'disponivel', motivo_retirada = null, estado_conservacao = p_conservacao
  where codigo = p_codigo;
end;
$$;

revoke execute on function public.registar_exemplar(text, text) from public, anon;
revoke execute on function public.retirar_exemplar(text, text) from public, anon;
revoke execute on function public.repor_exemplar(text, text) from public, anon;
grant execute on function public.registar_exemplar(text, text) to authenticated;
grant execute on function public.retirar_exemplar(text, text) to authenticated;
grant execute on function public.repor_exemplar(text, text) to authenticated;
