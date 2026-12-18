-- 0002_indices.sql
-- Índices para as pesquisas responderem depressa (RNF-P03).
-- pg_trgm permite procurar parte de um texto ("harry" encontra "Harry Potter").
create extension if not exists pg_trgm with schema extensions;

-- Catálogo: título e autor (o ISBN já é a chave primária)
create index livros_titulo_trgm  on public.livros  using gin (titulo extensions.gin_trgm_ops);
create index autores_nome_trgm   on public.autores using gin (nome extensions.gin_trgm_ops);

-- Leitores: nome, email e telemóvel (o número de leitor já é UNIQUE)
create index perfis_nome_trgm    on public.perfis using gin (nome extensions.gin_trgm_ops);
create index perfis_telemovel    on public.perfis (telemovel);

-- Chaves estrangeiras mais usadas nas listas
create index exemplares_isbn          on public.exemplares (isbn);
create index livro_autores_autor      on public.livro_autores (autor_id);
create index livro_generos_genero     on public.livro_generos (genero_id);
create index emprestimos_leitor       on public.emprestimos (leitor_id);
create index emprestimos_estado_prazo on public.emprestimos (estado, data_prevista_devolucao);
create index multas_estado            on public.multas (estado);
create index reservas_isbn_estado     on public.reservas (isbn, estado, data_reserva);
create index avaliacoes_isbn          on public.avaliacoes (isbn);
create index denuncias_estado         on public.denuncias (estado);
create index notificacoes_leitor      on public.notificacoes (leitor_id, lida);f f f 