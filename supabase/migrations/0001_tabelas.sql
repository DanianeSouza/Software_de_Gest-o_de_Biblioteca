-- 0001_tabelas.sql
-- Cria as 22 tabelas do modelo relacional (docs/base_de_dados) com chaves,
-- restrições UNIQUE, CHECK e NOT NULL. A RLS fica ativa em todas as tabelas;
-- as políticas estão em 0003_rls.sql.
-- Valores das enumerações em minúsculas e sem acentos (ex.: 'por_pagar').

-- ---------------------------------------------------------------- sequências
-- Número de leitor e código do exemplar gerados automaticamente (CL-02, CL-26)
create sequence public.numero_leitor_seq start 1000;
create sequence public.exemplar_codigo_seq start 1;

-- ---------------------------------------------------------------- regras
create table public.regulamento (
  id                    bigint generated always as identity primary key,
  data_inicio           date not null unique,
  prazo_emprestimo_dias int not null default 15 check (prazo_emprestimo_dias > 0),
  valor_multa_dia       numeric(6,2) not null default 0.15 check (valor_multa_dia >= 0),
  max_livros            int not null default 3 check (max_livros > 0),
  max_prolongamentos    int not null default 1 check (max_prolongamentos >= 0),
  dias_prolongamento    int not null default 15 check (dias_prolongamento > 0),
  max_reservas          int not null default 3 check (max_reservas >= 0)
);

-- ---------------------------------------------------------------- catálogo
create table public.generos (
  id   bigint generated always as identity primary key,
  nome text not null unique
);

create table public.autores (
  id   bigint generated always as identity primary key,
  nome text not null
);

create table public.fontes_bibliograficas (
  id         bigint generated always as identity primary key,
  nome       text not null unique,
  prioridade int not null default 1,
  ativa      boolean not null default true
);

-- ---------------------------------------------------------------- WP#1 leitores
create table public.perfis (
  id               uuid primary key references auth.users (id) on delete cascade,
  papel            text not null default 'leitor' check (papel in ('leitor', 'bibliotecario')),
  numero_leitor    bigint unique,
  nome             text not null,
  email            text not null unique,
  telemovel        text check (telemovel ~ '^\+?[0-9]{9,15}$'),
  data_nascimento  date,
  fotografia_path  text,
  consentimento_em timestamptz,
  criado_em        timestamptz not null default now(),
  -- um leitor tem sempre número, telemóvel, data de nascimento e consentimento (CL-10, RNF-F04)
  constraint perfis_dados_leitor check (
    papel <> 'leitor' or (numero_leitor is not null and telemovel is not null
                          and data_nascimento is not null and consentimento_em is not null)
  )
);

create table public.interesses (
  leitor_id uuid   not null references public.perfis (id) on delete cascade,
  genero_id bigint not null references public.generos (id) on delete cascade,
  primary key (leitor_id, genero_id)
);

-- ---------------------------------------------------------------- WP#2 livros
create table public.livros (
  isbn      text primary key check (isbn ~ '^97[89][0-9]{10}$'),  -- ISBN-13 (CL-20)
  titulo    text not null,
  descricao text,
  capa_path text,
  criado_em timestamptz not null default now()
);

-- "on update cascade": corrigir o ISBN de um livro atualiza as tabelas ligadas (CL-28)
create table public.livro_generos (
  isbn      text   not null references public.livros (isbn) on update cascade on delete cascade,
  genero_id bigint not null references public.generos (id),
  primary key (isbn, genero_id)
);

create table public.livro_autores (
  isbn     text     not null references public.livros (isbn) on update cascade on delete cascade,
  autor_id bigint   not null references public.autores (id),
  ordem    smallint not null default 1 check (ordem > 0),
  primary key (isbn, autor_id)
);

create table public.origens_dados (
  isbn      text not null references public.livros (isbn) on update cascade on delete cascade,
  campo     text not null check (campo in ('titulo', 'autores', 'descricao', 'capa', 'generos')),
  fonte_id  bigint references public.fontes_bibliograficas (id),  -- null = escrito à mão
  obtido_em timestamptz not null default now(),
  primary key (isbn, campo)
);

create table public.exemplares (
  codigo             text primary key
                     default ('EX-' || lpad(nextval('public.exemplar_codigo_seq')::text, 6, '0')),
  isbn               text not null references public.livros (isbn) on update cascade,
  estado_conservacao text not null default 'bom'
                     check (estado_conservacao in ('novo', 'bom', 'razoavel', 'mau')),
  estado_circulacao  text not null default 'disponivel'
                     check (estado_circulacao in ('disponivel', 'emprestado', 'fora_circulacao')),
  motivo_retirada    text,
  -- quem retira de circulação indica o motivo (RF-09)
  constraint exemplares_motivo check (estado_circulacao <> 'fora_circulacao' or motivo_retirada is not null)
);

-- ---------------------------------------------------------------- WP#3 empréstimos
-- leitor_id fica a null quando a conta é eliminada: o histórico fica anónimo (CL-14)
create table public.emprestimos (
  id                      bigint generated always as identity primary key,
  leitor_id               uuid references public.perfis (id) on delete set null,
  exemplar_codigo         text not null references public.exemplares (codigo) on update cascade,
  bibliotecario_id        uuid references public.perfis (id) on delete set null,
  regulamento_id          bigint not null references public.regulamento (id),
  data_emprestimo         timestamptz not null default now(),
  data_prevista_devolucao date not null,
  data_devolucao          timestamptz,
  n_prolongamentos        smallint not null default 0 check (n_prolongamentos >= 0),
  estado                  text not null default 'emprestado' check (estado in ('emprestado', 'devolvido')),
  constraint emprestimos_devolucao check ((estado = 'devolvido') = (data_devolucao is not null))
);

-- Um único empréstimo ativo por exemplar, mesmo com pedidos ao mesmo tempo (BD8, RNF-R01)
create unique index emprestimos_um_ativo_por_exemplar
  on public.emprestimos (exemplar_codigo) where estado = 'emprestado';

create table public.multas (
  id                 bigint generated always as identity primary key,
  emprestimo_id      bigint not null references public.emprestimos (id) on delete cascade,
  tipo               text not null default 'atraso' check (tipo in ('atraso')),  -- outros tipos no futuro (CL-38)
  valor              numeric(8,2) not null default 0 check (valor >= 0),
  estado             text not null default 'por_pagar' check (estado in ('por_pagar', 'paga')),
  data_pagamento     timestamptz,
  pago_registado_por uuid references public.perfis (id) on delete set null,
  unique (emprestimo_id, tipo),
  constraint multas_pagamento check ((estado = 'paga') = (data_pagamento is not null))
);

create table public.danos (
  id            bigint generated always as identity primary key,
  emprestimo_id bigint not null unique references public.emprestimos (id) on delete cascade,
  descricao     text not null,
  registado_em  timestamptz not null default now()
);

create table public.fotografias_dano (
  id        bigint generated always as identity primary key,
  dano_id   bigint not null references public.danos (id) on delete cascade,
  foto_path text not null
);

create table public.reservas (
  id            bigint generated always as identity primary key,
  leitor_id     uuid not null references public.perfis (id) on delete cascade,
  isbn          text not null references public.livros (isbn) on update cascade on delete cascade,
  emprestimo_id bigint unique references public.emprestimos (id) on delete set null,
  data_reserva  timestamptz not null default now(),
  estado        text not null default 'em_espera' check (estado in ('em_espera', 'concluida', 'cancelada'))
);

-- Um leitor só tem uma reserva em espera para o mesmo livro
create unique index reservas_uma_em_espera_por_livro
  on public.reservas (leitor_id, isbn) where estado = 'em_espera';

-- ---------------------------------------------------------------- WP#4 avaliações
create table public.avaliacoes (
  id                bigint generated always as identity primary key,
  leitor_id         uuid references public.perfis (id) on delete set null,
  isbn              text not null references public.livros (isbn) on update cascade on delete cascade,
  classificacao     smallint not null check (classificacao between 1 and 5),
  comentario        text,
  data              timestamptz not null default now(),
  estado_comentario text not null default 'publicado' check (estado_comentario in ('publicado', 'removido')),
  unique (leitor_id, isbn)  -- uma avaliação por leitor e por livro (D8)
);

create table public.denuncias (
  id           bigint generated always as identity primary key,
  avaliacao_id bigint not null references public.avaliacoes (id) on delete cascade,
  leitor_id    uuid references public.perfis (id) on delete set null,
  motivo       text not null,
  estado       text not null default 'pendente' check (estado in ('pendente', 'resolvida')),
  data         timestamptz not null default now(),
  unique (avaliacao_id, leitor_id)
);

create table public.marcacoes_util (
  avaliacao_id bigint not null references public.avaliacoes (id) on delete cascade,
  leitor_id    uuid   not null references public.perfis (id) on delete cascade,
  data         timestamptz not null default now(),
  primary key (avaliacao_id, leitor_id)
);

-- ---------------------------------------------------------------- WP#5 notificações (bónus)
create table public.notificacoes (
  id         bigint generated always as identity primary key,
  leitor_id  uuid not null references public.perfis (id) on delete cascade,
  tipo       text not null check (tipo in ('emprestimo', 'lembrete', 'reserva')),
  mensagem   text not null,
  enviada_em timestamptz not null default now(),
  lida       boolean not null default false
);

create table public.preferencias_notificacao (
  leitor_id   uuid primary key references public.perfis (id) on delete cascade,
  emprestimos boolean not null default true,
  lembretes   boolean not null default true,
  reservas    boolean not null default true
);

create table public.dispositivos (
  id         bigint generated always as identity primary key,
  perfil_id  uuid not null references public.perfis (id) on delete cascade,
  token_fcm  text not null unique,
  plataforma text not null check (plataforma in ('android', 'ios', 'web'))
);

-- ---------------------------------------------------------------- RLS ativa em todas as tabelas
-- Sem políticas, ninguém lê nem escreve pela app até ao 0003_rls.sql.
alter table public.regulamento              enable row level security;
alter table public.generos                  enable row level security;
alter table public.autores                  enable row level security;
alter table public.fontes_bibliograficas    enable row level security;
alter table public.perfis                   enable row level security;
alter table public.interesses               enable row level security;
alter table public.livros                   enable row level security;
alter table public.livro_generos            enable row level security;
alter table public.livro_autores            enable row level security;
alter table public.origens_dados            enable row level security;
alter table public.exemplares               enable row level security;
alter table public.emprestimos              enable row level security;
alter table public.multas                   enable row level security;
alter table public.danos                    enable row level security;
alter table public.fotografias_dano         enable row level security;
alter table public.reservas                 enable row level security;
alter table public.avaliacoes               enable row level security;
alter table public.denuncias                enable row level security;
alter table public.marcacoes_util           enable row level security;
alter table public.notificacoes             enable row level security;
alter table public.preferencias_notificacao enable row level security;
alter table public.dispositivos             enable row level security;

-- ---------------------------------------------------------------- configuração inicial
-- 1.ª versão das regras: 15 dias, 0,15 €/dia, 3 livros, 1 prolongamento de 15 dias, 3 reservas
insert into public.regulamento (data_inicio) values ('2026-01-01');

insert into public.fontes_bibliograficas (nome, prioridade) values
  ('Google Books', 1),
  ('Open Library', 2);