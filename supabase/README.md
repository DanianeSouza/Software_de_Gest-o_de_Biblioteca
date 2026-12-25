# Supabase

Base de dados PostgreSQL do projeto, criada só a partir dos scripts deste repositório (RNF-S06).

## Ordem para recriar a base de dados

Correr no SQL Editor do Supabase, por esta ordem:

| Ficheiro | Conteúdo | Card |
|---|---|---|
| `migrations/0001_tabelas.sql` | 22 tabelas, restrições, RLS ativa, 1.ª versão do regulamento | 18 |
| `migrations/0002_indices.sql` | índices das pesquisas | 18 |
| `migrations/0003_rls.sql` | papéis e políticas RLS | 19 |
| `migrations/0004_storage.sql` | buckets e políticas do Storage | 20 |
| `migrations/0005_registo_perfil.sql` | criação do perfil no registo | 23 |
| `migrations/0006_registar_livro.sql` | funções `isbn13_valido` e `registar_livro` (livro, autores, géneros e origens numa transação) | 31 |
| `migrations/0007_pesquisar_livros.sql` | extensão `unaccent` e função `pesquisar_livros` (pesquisa sem acentos, paginada) | 36 |
| `migrations/0008_exemplares.sql` | funções `registar_exemplar`, `retirar_exemplar` e `repor_exemplar` | 34 |
| `migrations/0009_disponibilidade_realtime.sql` | tabela `disponibilidade_livros` (atualizada por trigger), Supabase Realtime e `pesquisar_livros` a usá-la | 35 |
| `migrations/0010_atualizar_livro.sql` | coluna `livros.atualizado_em` e função `atualizar_livro` (corrigir ISBN, bloqueio otimista) | 33 |
| `migrations/0011_sugerir_autores.sql` | função `sugerir_autores` (autores com nome parecido) | 31/32 |
| `seed.sql` | dados iniciais dos docentes | 21 |

## Ligação da app

Copiar `app/.env.example` para `app/.env` e preencher com o URL e a chave pública do projeto.
A chave `service_role` nunca vai para a app nem para o Git.