-- 0007_pesquisar_livros.sql
-- Pesquisa do catálogo por texto (título ou autor) e por género (US11, RF-11, UC08).
-- O catálogo é público: funciona sem sessão (RN-11.5). Corre com as permissões de
-- quem chama (security invoker), por isso a RLS do 0003 continua a decidir o que se lê.

-- unaccent: "camoes" encontra "Camões" (RN-11.1)
create extension if not exists unaccent with schema extensions;

-- Texto sem acentos e em minúsculas, para comparar
create or replace function public.texto_pesquisa(p_texto text)
returns text
language sql
stable
set search_path = ''
as $$
  select lower(extensions.unaccent(coalesce(p_texto, '')));
$$;

-- Devolve uma página de resultados (20 por omissão, RN-11.3), por relevância e depois
-- por título (RN-11.4). Sem texto e sem género devolve o catálogo todo por título.
create or replace function public.pesquisar_livros(
  p_texto  text   default null,
  p_genero bigint default null,
  p_limite int    default 20,
  p_desvio int    default 0
)
returns table (
  isbn                   text,
  titulo                 text,
  capa_path              text,
  autores                text[],
  exemplares_disponiveis int
)
language sql
stable
security invoker
set search_path = ''
as $$
  with pedido as (
    select nullif(trim(public.texto_pesquisa(p_texto)), '') as texto
  ),
  candidatos as (
    select
      l.isbn,
      l.titulo,
      l.capa_path,
      coalesce(array_agg(a.nome order by la.ordem) filter (where a.id is not null), '{}') as autores,
      greatest(
        extensions.similarity(public.texto_pesquisa(l.titulo), max(p.texto)),
        coalesce(max(extensions.similarity(public.texto_pesquisa(a.nome), p.texto)), 0)
      ) as relevancia
    from public.livros l
    cross join pedido p
    left join public.livro_autores la on la.isbn = l.isbn
    left join public.autores a on a.id = la.autor_id
    where (p_genero is null
           or exists (select 1 from public.livro_generos lg
                      where lg.isbn = l.isbn and lg.genero_id = p_genero))
    group by l.isbn, l.titulo, l.capa_path
    having max(p.texto) is null
        or public.texto_pesquisa(l.titulo) like '%' || max(p.texto) || '%'
        or bool_or(public.texto_pesquisa(a.nome) like '%' || p.texto || '%')
  )
  select
    c.isbn,
    c.titulo,
    c.capa_path,
    c.autores,
    (select count(*)::int from public.exemplares e
     where e.isbn = c.isbn and e.estado_circulacao = 'disponivel') as exemplares_disponiveis
  from candidatos c
  order by c.relevancia desc, c.titulo, c.isbn
  limit least(greatest(coalesce(p_limite, 20), 1), 50)
  offset greatest(coalesce(p_desvio, 0), 0);
$$;

revoke execute on function public.pesquisar_livros(text, bigint, int, int) from public;
grant execute on function public.pesquisar_livros(text, bigint, int, int) to anon, authenticated;
grant execute on function public.texto_pesquisa(text) to anon, authenticated;
