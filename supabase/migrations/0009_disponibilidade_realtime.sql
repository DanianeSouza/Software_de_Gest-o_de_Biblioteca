-- 0009_disponibilidade_realtime.sql
-- Nº de exemplares disponíveis por livro, sempre atualizado, para o detalhe e a
-- pesquisa (US10, RF-10) e para o Supabase Realtime (pedido do professor, 25/12/2026).
--
-- Porquê uma tabela à parte: o leitor (ou quem não tem sessão) só pode ver quantos
-- exemplares há disponíveis, nunca os códigos (RN-10.2, CA-10.7). O Realtime envia
-- linhas inteiras, por isso a tabela publicada só tem o ISBN e o número.

create table if not exists public.disponibilidade_livros (
  isbn                   text primary key
                         references public.livros (isbn) on update cascade on delete cascade,
  exemplares_disponiveis int not null default 0 check (exemplares_disponiveis >= 0),
  atualizado_em          timestamptz not null default now()
);

alter table public.disponibilidade_livros enable row level security;

drop policy if exists "disponibilidade: todos leem" on public.disponibilidade_livros;
create policy "disponibilidade: todos leem" on public.disponibilidade_livros
  for select to anon, authenticated using (true);
-- Ninguém escreve diretamente: só o trigger abaixo.

-- Recalcula o nº de disponíveis de um livro
create or replace function public.recalcular_disponibilidade(p_isbn text)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.disponibilidade_livros (isbn, exemplares_disponiveis, atualizado_em)
  select l.isbn,
         (select count(*) from public.exemplares e
          where e.isbn = l.isbn and e.estado_circulacao = 'disponivel'),
         now()
  from public.livros l
  where l.isbn = p_isbn
  on conflict (isbn) do update
    set exemplares_disponiveis = excluded.exemplares_disponiveis,
        atualizado_em = excluded.atualizado_em
    where public.disponibilidade_livros.exemplares_disponiveis
          is distinct from excluded.exemplares_disponiveis;
$$;
revoke execute on function public.recalcular_disponibilidade(text) from public, anon, authenticated;

-- Corre sempre que um exemplar é criado, muda de estado ou de livro (RF-09, WP#3)
create or replace function public.exemplares_disponibilidade()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op in ('INSERT', 'UPDATE') then
    perform public.recalcular_disponibilidade(new.isbn);
  end if;
  if tg_op = 'DELETE' or (tg_op = 'UPDATE' and old.isbn is distinct from new.isbn) then
    perform public.recalcular_disponibilidade(old.isbn);
  end if;
  return null;
end;
$$;

drop trigger if exists exemplares_disponibilidade on public.exemplares;
create trigger exemplares_disponibilidade
  after insert or delete or update of estado_circulacao, isbn on public.exemplares
  for each row execute function public.exemplares_disponibilidade();

-- Um livro novo começa com 0 disponíveis
create or replace function public.livros_disponibilidade()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.recalcular_disponibilidade(new.isbn);
  return null;
end;
$$;

drop trigger if exists livros_disponibilidade on public.livros;
create trigger livros_disponibilidade
  after insert on public.livros
  for each row execute function public.livros_disponibilidade();

-- Preenche os livros que já existem
select public.recalcular_disponibilidade(isbn) from public.livros;

-- Supabase Realtime: a app recebe as mudanças desta tabela
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables
                     where pubname = 'supabase_realtime'
                       and schemaname = 'public' and tablename = 'disponibilidade_livros') then
    alter publication supabase_realtime add table public.disponibilidade_livros;
  end if;
end;
$$;

-- A pesquisa (0007) passa a usar esta tabela: funciona mesmo que a RLS
-- esconda os exemplares de quem não é bibliotecário.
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
    coalesce(d.exemplares_disponiveis, 0) as exemplares_disponiveis
  from candidatos c
  left join public.disponibilidade_livros d on d.isbn = c.isbn
  order by c.relevancia desc, c.titulo, c.isbn
  limit least(greatest(coalesce(p_limite, 20), 1), 50)
  offset greatest(coalesce(p_desvio, 0), 0);
$$;
