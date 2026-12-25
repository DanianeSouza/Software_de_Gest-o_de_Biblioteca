# Card 60 — Cópias locais para consulta sem rede

**Responsável:** Daniane Souza (base em `core/` e WP#2) · **Revisor:** Guilherme Gomes
**Origem:** resposta do docente ao documento M5 (CL-82, CL-83) · RNF-R06, RNF-R05 · AD7

> Sem rede, a app mostra a última versão guardada do que é relevante, em modo de leitura, com a hora. Não há escritas locais nem sincronização posterior (CL-83).

## Decisões de design

| Decisão | Porquê |
|---|---|
| Contrato `CacheLocal` em `core/cache/` (guardar e ler JSON por chave, com a hora) | Cada WP usa a mesma peça; o repositório não sabe que é SQLite |
| `CacheLocalSqflite`: uma tabela `cache(chave, json, guardado_em)`, só as 200 cópias mais recentes | O sqflite é o que o M5 usa; a web, onde não funciona, já não é avaliada (CL-80) |
| A base de dados só abre na primeira vez que é precisa | O arranque da app não fica mais lento |
| O repositório guarda o que recebe do servidor e, **só quando falha a rede**, devolve a cópia com `copiaDe` (a hora) | Um erro do servidor (ex.: sem permissão) não deve esconder-se atrás de dados antigos |
| Um erro na cópia local é ignorado | A cópia é um extra: nunca impede de mostrar os dados do servidor |
| Os models ganham `toJson` no mesmo formato do `fromJson` (testado com ida e volta) | A cópia volta a ser lida pelo mesmo código |
| `avisoCopiaLocal(hora)`: "Sem ligação. A mostrar os dados guardados às 20:05 de 25/12." | O ecrã mostra sempre o mesmo texto (RNF-U05) |
| No detalhe, quando o Realtime manda um nº novo, o detalhe deixa de ser cópia | O nº voltou a vir do servidor |

## O que fica guardado (WP#2)

| Dado | Chave |
|---|---|
| Cada página de cada pesquisa | `pesquisa|<texto>|<género>|<página>` |
| Cada detalhe de livro aberto | `detalhe|<isbn>` |

## Implementação

| Camada | Ficheiros |
|---|---|
| Core | `core/cache/cache_local.dart`, `core/cache/cache_local_sqflite.dart` · registo no `injection_container.dart` |
| Domain | `PaginaLivros.copiaDe`, `DetalheLivro.copiaDe` |
| Data | `LivroResumoModel.toJson`, `DetalheLivroModel.toJson` · `LivroRepositoryImpl(remote, cache:)` |
| Presentation | `PesquisaState.copiaDe`; o `DetalheLivroState` já tem o `detalhe.copiaDe` |
| Dependências | `sqflite`, `path` |

## Testes

| O quê | Onde |
|---|---|
| Aviso e substituição da cópia (2) | `test/core/cache/cache_local_test.dart` (com `CacheLocalMemoria`, sem SQLite) |
| `toJson` ↔ `fromJson` (2) | `test/features/livros/data/models/modelos_cache_test.dart` |
| Repositório com cópia (4): sem rede devolve a cópia; sem cópia dá "Sem ligação"; erro do servidor não usa a cópia; detalhe | `test/features/livros/data/repositories/livro_repository_impl_test.dart` |
| `PesquisaBloc` com cópia (1) | `test/features/livros/presentation/bloc/pesquisa_bloc_test.dart` |

## Por fazer

- WP#3: os meus empréstimos e as minhas reservas (o Guilherme usa o mesmo `CacheLocal`).
- Ecrãs: mostrar o `avisoCopiaLocal` e bloquear as ações que alteram dados sem rede.
