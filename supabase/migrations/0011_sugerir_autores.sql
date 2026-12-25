-- 0011_sugerir_autores.sql
-- Sugere autores que já existem com um nome parecido, para não criar repetidos
-- (US6/US7, RN-07.5, RN-06.8): "Tolkien, J. R. R." e "J.R.R. Tolkien" são o mesmo autor.
-- Usa o pg_trgm (0002) e o unaccent (0007). Corre com as permissões de quem chama.

-- Nome sem acentos, sem pontuação, em minúsculas e com "Apelido, Nome" virado ao contrário
create or replace function public.nome_autor_comparavel(p_nome text)
returns text
language sql
stable
set search_path = ''
as $$
  select trim(regexp_replace(
           lower(extensions.unaccent(
             case when position(',' in coalesce(p_nome, '')) > 0
                  then split_part(p_nome, ',', 2) || ' ' || split_part(p_nome, ',', 1)
                  else coalesce(p_nome, '') end)),
           '[^a-z0-9]+', ' ', 'g'));
$$;

create or replace function public.sugerir_autores(p_nome text, p_limite int default 5)
returns table (id bigint, nome text, semelhanca real)
language sql
stable
security invoker
set search_path = ''
as $$
  with pedido as (select public.nome_autor_comparavel(p_nome) as n)
  select a.id, a.nome,
         extensions.similarity(public.nome_autor_comparavel(a.nome), p.n) as semelhanca
  from public.autores a
  cross join pedido p
  where length(p.n) >= 3
    and extensions.similarity(public.nome_autor_comparavel(a.nome), p.n) >= 0.4
  order by semelhanca desc, a.nome
  limit least(greatest(coalesce(p_limite, 5), 1), 10);
$$;

revoke execute on function public.sugerir_autores(text, int) from public, anon;
grant execute on function public.sugerir_autores(text, int) to authenticated;
grant execute on function public.nome_autor_comparavel(text) to authenticated;
