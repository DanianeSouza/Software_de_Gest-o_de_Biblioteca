-- 0006_registar_livro.sql
-- Regista um livro com os autores, os géneros e a origem de cada campo numa só
-- transação (US6, RF-06; US7, RN-07.3).
-- Corre com as permissões de quem chama (security invoker): a RLS do 0003
-- garante que só um bibliotecário escreve no catálogo.
-- Erros: 23505 = ISBN já existe · 22023 = dados inválidos · 42501 = sem permissão.

-- Dígito de controlo do ISBN-13 (pesos 1 e 3): o servidor também o confirma (RNF-R02)
create or replace function public.isbn13_valido(p_isbn text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select p_isbn ~ '^97[89][0-9]{10}$'
     and (10 - (select sum(substr(p_isbn, i, 1)::int * case when i % 2 = 1 then 1 else 3 end)
                from generate_series(1, 12) as i) % 10) % 10 = substr(p_isbn, 13, 1)::int;
$$;

-- Versão anterior (sem origens), caso já tenha sido criada
drop function if exists public.registar_livro(text, text, text, text, text[], bigint[]);

-- p_origens: { "titulo": "Google Books", ... } com o nome da fonte de cada campo.
-- Um campo que não aparece foi escrito à mão: origem "Bibliotecário" (fonte_id null).
create or replace function public.registar_livro(
  p_isbn       text,
  p_titulo     text,
  p_descricao  text,
  p_capa_path  text,
  p_autores    text[],
  p_generos    bigint[],
  p_origens    jsonb default '{}'::jsonb,
  p_obtido_em  timestamptz default now()
)
returns text
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_nome     text;
  v_autor_id bigint;
  v_ordem    int := 0;
  v_campo    text;
  v_fonte    text;
  v_fonte_id bigint;
begin
  if not public.isbn13_valido(p_isbn) then
    raise exception 'ISBN inválido.' using errcode = '22023';
  end if;
  -- Pelo menos um autor com nome (nomes vazios não contam)
  if not exists (select 1 from unnest(p_autores) as a where trim(a) <> '') then
    raise exception 'Indique pelo menos um autor.' using errcode = '22023';
  end if;
  -- Pelo menos um género, todos existentes (um id vazio ou desconhecido é recusado)
  if coalesce(array_length(p_generos, 1), 0) = 0
     or exists (select 1 from unnest(p_generos) as g
                where g is null or not exists (select 1 from public.generos where id = g)) then
    raise exception 'Escolha pelo menos um género.' using errcode = '22023';
  end if;

  insert into public.livros (isbn, titulo, descricao, capa_path)
  values (p_isbn, trim(p_titulo), nullif(trim(p_descricao), ''), p_capa_path);

  -- Autores: usa o que já existe com o mesmo nome; senão, cria-o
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
    values (p_isbn, v_autor_id, v_ordem)
    on conflict do nothing;
  end loop;

  insert into public.livro_generos (isbn, genero_id)
  select p_isbn, g from unnest(p_generos) as g
  on conflict do nothing;

  -- Origem de cada campo (RN-07.3): fonte escolhida ou null = Bibliotecário
  foreach v_campo in array array['titulo', 'autores', 'descricao', 'capa', 'generos'] loop
    v_fonte := p_origens ->> v_campo;
    v_fonte_id := null;
    if v_fonte is not null then
      select id into v_fonte_id from public.fontes_bibliograficas where nome = v_fonte;
      if v_fonte_id is null then
        raise exception 'Fonte desconhecida: %.', v_fonte using errcode = '22023';
      end if;
    end if;
    insert into public.origens_dados (isbn, campo, fonte_id, obtido_em)
    values (p_isbn, v_campo, v_fonte_id, coalesce(p_obtido_em, now()));
  end loop;

  return p_isbn;
end;
$$;

revoke execute on function public.registar_livro(text, text, text, text, text[], bigint[], jsonb, timestamptz) from public, anon;
grant execute on function public.registar_livro(text, text, text, text, text[], bigint[], jsonb, timestamptz) to authenticated;
