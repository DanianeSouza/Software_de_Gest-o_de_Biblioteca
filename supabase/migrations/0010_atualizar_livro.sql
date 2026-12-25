-- 0010_atualizar_livro.sql
-- Atualizar os dados de um livro, incluindo corrigir o ISBN (US8, RF-08, UC12, CL-28).
-- A capa é tratada à parte, com o Storage (card 20).
-- Corre com as permissões de quem chama (security invoker): a RLS do 0003 garante que
-- só um bibliotecário altera o catálogo (RN-08.4, CA-08.5).
-- Erros: 23505 = o novo ISBN já existe · 22023 = dados inválidos · 42501 = sem permissão
--        40001 = o livro foi alterado por outro bibliotecário (RN-08.6, CA-08.8).

-- Versão do livro, para saber se mudou desde que o formulário foi aberto (RN-08.6)
alter table public.livros
  add column if not exists atualizado_em timestamptz not null default now();

create or replace function public.atualizar_livro(
  p_isbn_atual text,
  p_isbn_novo  text,
  p_titulo     text,
  p_descricao  text,
  p_autores    text[],
  p_generos    bigint[],
  p_versao     timestamptz,
  p_origens    jsonb default '{}'::jsonb
)
returns timestamptz
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_versao   timestamptz;
  v_nova     timestamptz := clock_timestamp();
  v_nome     text;
  v_autor_id bigint;
  v_ordem    int := 0;
  v_campo    text;
  v_fonte    text;
  v_fonte_id bigint;
begin
  if not public.isbn13_valido(p_isbn_novo) then
    raise exception 'ISBN inválido.' using errcode = '22023';  -- CA-08.4
  end if;
  if nullif(trim(p_titulo), '') is null then
    raise exception 'Escreva o título do livro.' using errcode = '22023';
  end if;
  if not exists (select 1 from unnest(p_autores) as a where trim(a) <> '') then
    raise exception 'Indique pelo menos um autor.' using errcode = '22023';
  end if;
  if coalesce(array_length(p_generos, 1), 0) = 0
     or exists (select 1 from unnest(p_generos) as g
                where g is null or not exists (select 1 from public.generos where id = g)) then
    raise exception 'Escolha pelo menos um género.' using errcode = '22023';
  end if;

  -- Bloqueia o livro: dois bibliotecários a guardar ao mesmo tempo não se atropelam
  select atualizado_em into v_versao
  from public.livros where isbn = p_isbn_atual
  for update;

  if v_versao is null then
    -- O livro existe mas a RLS não deixa alterá-lo: não é bibliotecário
    if exists (select 1 from public.livros where isbn = p_isbn_atual) then
      raise exception 'Só um bibliotecário pode alterar livros.' using errcode = '42501';
    end if;
    raise exception 'Livro não encontrado.' using errcode = '22023';
  end if;
  if p_versao is null or v_versao <> p_versao then
    raise exception 'O livro foi alterado por outro bibliotecário. Veja os dados mais recentes.'
      using errcode = '40001';  -- CA-08.8
  end if;

  -- "on update cascade" leva o ISBN novo aos exemplares, autores, géneros, origens,
  -- reservas, avaliações e disponibilidade (CA-08.6)
  update public.livros
  set isbn = p_isbn_novo,
      titulo = trim(p_titulo),
      descricao = nullif(trim(p_descricao), ''),
      atualizado_em = v_nova
  where isbn = p_isbn_atual;

  -- Autores: substitui a lista, reaproveitando os que já existem com o mesmo nome
  delete from public.livro_autores where isbn = p_isbn_novo;
  foreach v_nome in array p_autores loop
    v_nome := trim(v_nome);
    continue when v_nome = '';
    v_ordem := v_ordem + 1;
    v_autor_id := null;
    select id into v_autor_id from public.autores where lower(nome) = lower(v_nome) limit 1;
    if v_autor_id is null then
      insert into public.autores (nome) values (v_nome) returning id into v_autor_id;
    end if;
    insert into public.livro_autores (isbn, autor_id, ordem)
    values (p_isbn_novo, v_autor_id, v_ordem)
    on conflict do nothing;
  end loop;

  -- Géneros: substitui a lista
  delete from public.livro_generos where isbn = p_isbn_novo;
  insert into public.livro_generos (isbn, genero_id)
  select p_isbn_novo, g from unnest(p_generos) as g
  on conflict do nothing;

  -- Origem de cada campo alterável (RN-07.3); a da capa fica para o Storage
  foreach v_campo in array array['titulo', 'autores', 'descricao', 'generos'] loop
    v_fonte := p_origens ->> v_campo;
    v_fonte_id := null;
    if v_fonte is not null then
      select id into v_fonte_id from public.fontes_bibliograficas where nome = v_fonte;
      if v_fonte_id is null then
        raise exception 'Fonte desconhecida: %.', v_fonte using errcode = '22023';
      end if;
    end if;
    insert into public.origens_dados (isbn, campo, fonte_id, obtido_em)
    values (p_isbn_novo, v_campo, v_fonte_id, v_nova)
    on conflict (isbn, campo) do update
      set fonte_id = excluded.fonte_id, obtido_em = excluded.obtido_em;
  end loop;

  return v_nova;
end;
$$;

revoke execute on function public.atualizar_livro(text, text, text, text, text[], bigint[], timestamptz, jsonb) from public, anon;
grant execute on function public.atualizar_livro(text, text, text, text, text[], bigint[], timestamptz, jsonb) to authenticated;
