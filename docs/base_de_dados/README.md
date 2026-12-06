# Base de dados

## Modelo relacional de dados (v1)

Derivado do [modelo de domínio](../parte1/01_modelo_dominio/README.md), com PK/FK e notação pé de galinha (slides *Requisitos e Modelação*, secção ERD). É a base do **CARD 17**; será revisto pelo Guilherme (Base de Dados) e pelo Diogo (Segurança) depois das respostas do cliente.

![Modelo relacional](modelo_relacional.png)

**Ficheiros:** `modelo_relacional.drawio` (editável) · `modelo_relacional.png`

## Decisões

| # | Decisão | Justificação |
|---|---|---|
| BD1 | Leitores e bibliotecários na mesma tabela `perfis`, com a coluna `papel` | Ligação 1:1 a `auth.users` do Supabase (como no LAB04); as políticas RLS usam o papel |
| BD2 | `livros.isbn` (ISBN-13) é a chave primária | Chave natural, única por regra de negócio (RN-06.3) |
| BD3 | `exemplares.codigo` é a chave primária | O enunciado diz que cada exemplar tem um código próprio |
| BD4 | Tabelas intermédias `livro_autores`, `interesses`, `marcacoes_util` | Resolvem as relações N:N (N:M → tabela, como nos slides do docente) |
| BD5 | `danos.emprestimo_id` único; `multas` com único (`emprestimo_id`, `tipo`) | No máximo um dano e uma multa de cada tipo por empréstimo |
| BD6 | Imagens só como caminho (`*_path`) | Ficheiros no Supabase Storage (capas públicas; fotografias de leitores e danos privadas) |
| BD7 | Tabela `regulamento` com os valores das regras | Prazos e multas iguais para todos e alteráveis sem nova versão da app |
| BD8 | Restrição: um único empréstimo ativo por exemplar | Impede o duplo empréstimo mesmo com pedidos simultâneos |

## Normalização

Todas as tabelas estão na **3.ª Forma Normal**: atributos atómicos (1FN), cada atributo não-chave depende da chave toda (2FN — relevante nas chaves compostas de `livro_autores`, `origens_dados`, `interesses`, `marcacoes_util`) e não há dependências transitivas (3FN — por exemplo, o nome do género está em `generos` e não repetido em `livros`).
