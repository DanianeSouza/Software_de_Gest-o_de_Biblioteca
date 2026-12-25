-- 0006_registar_livro.sql
-- Regista um livro com os autores e os géneros numa só transação (US6, RF-06).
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

create or replace function public.registar_livro(
  p_isbn       text,
  p_titulo     text,
  p_descricao  text,
  p_capa_path  text,
  p_autores    text[],
  p_generos    bigint[]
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
begin
  if not public.isbn13_valido(p_isbn) then
    raise exception 'ISBN inválido.' using errcode = '22023';
  end if;
  if coalesce(array_length(p_autores, 1), 0) = 0 then
    raise exception 'Indique pelo menos um autor.' using errcode = '22023';
  end if;
  if coalesce(array_length(p_generos, 1), 0) = 0 then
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

  return p_isbn;
end;
$$;

revoke execute on function public.registar_livro(text, text, text, text, text[], bigint[]) from public, anon;
grant execute on function public.registar_livro(text, text, text, text, text[], bigint[]) to authenticated;
