# Requisitos funcionais — WP#4 — Avaliações

**Responsável:** Daniel Souza · **Revisor:** Diogo Santos

> Atualizado a 11/12/2026 com as [respostas do cliente](../05_clarificacoes_cliente/clarificacoes.md). O que ficou ao critério do grupo está marcado como **(decisão do grupo)**.

**Conceitos usados** (ver [modelo de domínio](../01_modelo_dominio/README.md)): Avaliação, Denúncia, MarcaçãoÚtil, Leitor, Livro.

---

### RF-18 — Avaliar um livro emprestado

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-18 |
| **User Story** | US18 — Como Leitor quero avaliar um livro ao devolvê-lo, com uma classificação de 1 a 5 estrelas e um comentário opcional, para ajudar outros leitores a escolher o que ler. |
| **Ator** | Leitor |
| **Caso de uso** | UC25 |
| **Descrição** | A partir do momento em que o livro lhe é emprestado, o leitor pode dar uma classificação de 1 a 5 estrelas e, se quiser, escrever um comentário. |
| **Pré-condições** | O leitor tem sessão iniciada e tem ou já teve um empréstimo desse livro. |
| **Origem** | Enunciado §2 (*"não quer comentários ofensivos nem avaliações de quem nunca requisitou o livro"*) e §5 (US18); CL-50, CL-51, CL-52 |

**Regras de negócio**
- **RN-18.1** Só avalia quem tem ou já teve um empréstimo do livro (`Emprestado` ou `Devolvido`): considera-se que o leu. *(CL-51)*
- **RN-18.2** Uma avaliação por leitor e por livro; o leitor pode alterá-la quando quiser (RF-19). *(CL-50)*
- **RN-18.3** Pode avaliar-se a qualquer momento depois do empréstimo, durante ou depois dele. *(CL-50, CL-51)*
- **RN-18.4** Classificação obrigatória (inteiro de 1 a 5); comentário opcional, até 1000 caracteres.
- **RN-18.5** Não há filtro automático de linguagem: o comentário é publicado e, se for ofensivo, é tratado depois pelo bibliotecário (RF-28). *(CL-52)*

**Critérios de aceitação**
- **CA-18.1** Dado um leitor que tem o livro emprestado, quando o avalia com 4 estrelas sem comentário, então a avaliação fica publicada e a média do livro é atualizada.
- **CA-18.2** Dado um leitor que nunca requisitou o livro, quando envia uma avaliação diretamente à API, então o pedido é recusado.
- **CA-18.3** Dada uma classificação de 0 ou 6, quando é enviada, então é recusada.
- **CA-18.4** Dado um leitor que devolveu o livro há um ano, quando o avalia, então a avaliação é aceite.
- **CA-18.5** Dado um leitor que já avaliou o livro, quando tenta criar outra avaliação, então o sistema abre a existente para a alterar.

---

### RF-19 — Alterar ou eliminar uma avaliação

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-19 |
| **User Story** | US19 — Como Leitor quero alterar ou eliminar uma avaliação prévia, para corrigir a minha opinião ou retirá-la. |
| **Ator** | Leitor |
| **Caso de uso** | UC26 |
| **Descrição** | O autor de uma avaliação altera as estrelas e/ou o comentário, ou elimina a avaliação. |
| **Pré-condições** | O leitor tem sessão iniciada e é o autor da avaliação. |
| **Origem** | Enunciado §5 (US19); CL-50 |

**Regras de negócio**
- **RN-19.1** Só o autor pode alterar ou eliminar a sua avaliação.
- **RN-19.2** O autor pode alterar a avaliação as vezes que quiser. *(CL-50)*
- **RN-19.3** Ao eliminar, desaparecem também as marcações "útil" e as denúncias dessa avaliação.

**Critérios de aceitação**
- **CA-19.1** Dada uma avaliação de 3 estrelas, quando o autor a altera para 5, então a média do livro é recalculada.
- **CA-19.2** Dada uma avaliação, quando o autor a elimina, então deixa de aparecer e o nº de avaliações do livro diminui 1.
- **CA-19.3** Dado o leitor B, quando tenta alterar a avaliação do leitor A pela API, então o pedido é recusado.

---

### RF-20 — Ver classificação média, número de avaliações e comentários

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-20 |
| **User Story** | US20 — Como Leitor quero ver, no detalhe de um livro, a classificação média, o número de avaliações e a lista de comentários, ordenada pelos mais recentes ou pelos mais úteis, para decidir se o quero ler. |
| **Ator** | Leitor |
| **Caso de uso** | UC28 |
| **Descrição** | No detalhe do livro (RF-10), o sistema mostra a média, o total de avaliações e os comentários, com escolha da ordenação. |
| **Pré-condições** | O livro existe. |
| **Origem** | Enunciado §5 (US20) |

**Regras de negócio**
- **RN-20.1** Média com uma casa decimal; sem avaliações, mostra "Ainda sem avaliações".
- **RN-20.2** Ordenação: "Mais recentes" (data) ou "Mais úteis" (nº de marcações útil, depois data).
- **RN-20.3** Comentários removidos pelo bibliotecário não aparecem (RF-28), mas as estrelas contam para a média. **(decisão do grupo)**
- **RN-20.4** Lista paginada (10 comentários de cada vez).

**Critérios de aceitação**
- **CA-20.1** Dadas as avaliações 5, 4 e 3, quando o leitor abre o detalhe, então vê "4,0 (3 avaliações)".
- **CA-20.2** Dados dois comentários, um com 5 marcações útil e outro com 1, quando o leitor ordena por "Mais úteis", então o de 5 aparece primeiro.
- **CA-20.3** Dado um comentário removido pelo bibliotecário, quando o leitor vê a lista, então esse comentário não aparece.

---

### RF-21 — Marcar uma avaliação de outro leitor como útil

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-21 |
| **User Story** | US21 — Como Leitor quero marcar uma avaliação de outro leitor como útil, para as melhores avaliações aparecerem primeiro. |
| **Ator** | Leitor |
| **Caso de uso** | UC27 |
| **Descrição** | O leitor marca (ou desmarca) uma avaliação como útil. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Origem** | Enunciado §5 (US21); CL-55 |

**Regras de negócio**
- **RN-21.1** Uma marcação por leitor e por avaliação; pode ser retirada. **(decisão do grupo, CL-55)**
- **RN-21.2** Não se pode marcar a própria avaliação como útil. **(decisão do grupo, CL-55)**

**Critérios de aceitação**
- **CA-21.1** Dada uma avaliação com 2 "útil", quando um leitor a marca, então passa a 3.
- **CA-21.2** Dada uma avaliação que o leitor já marcou, quando toca de novo, então a marcação é retirada.
- **CA-21.3** Dada a própria avaliação, quando o autor tenta marcá-la, então a opção não está disponível e a API recusa.

---

### RF-22 — Consultar o Top 5 de livros mais bem avaliados

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-22 |
| **User Story** | US22 — Como Leitor ou Bibliotecário quero conhecer o Top 5 de livros mais bem avaliados, num período e, opcionalmente, num género, para descobrir os livros de que os leitores mais gostam. |
| **Ator** | Leitor, Bibliotecário |
| **Caso de uso** | UC29 |
| **Descrição** | O sistema mostra os 5 livros com mais avaliações e notas mais altas num período escolhido, com filtro opcional por género. |
| **Pré-condições** | Nenhuma. |
| **Origem** | Enunciado §5 (US22); CL-56, CL-57 |

**Regras de negócio**
- **RN-22.1** Períodos: último mês, último ano ou intervalo de datas personalizado. **(decisão do grupo)**
- **RN-22.2** Contam as avaliações feitas dentro do período (data da avaliação). **(decisão do grupo, CL-57)**
- **RN-22.3** Contam o número de avaliações e a nota: só entram livros com pelo menos 3 avaliações no período, ordenados pela média e, em caso de empate, pelo número de avaliações. *(CL-56; o mínimo de 3 é decisão do grupo)*
- **RN-22.4** Se ainda houver empate, fica à frente o livro com a avaliação mais recente.

**Critérios de aceitação**
- **CA-22.1** Dados 7 livros com ≥ 3 avaliações no último mês, quando o utilizador escolhe "Último mês", então vê os 5 com maior média, por ordem decrescente.
- **CA-22.2** Dado um livro com uma única avaliação de 5 estrelas, quando o Top 5 é calculado, então esse livro não entra.
- **CA-22.3** Dado o filtro "Romance", quando o utilizador consulta, então só aparecem livros desse género.
- **CA-22.4** Dados dois livros com média 4,5, um com 10 avaliações e outro com 4, quando o Top 5 é calculado, então o de 10 avaliações fica à frente.

---

### RF-28 — Denunciar e moderar comentários

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-28 |
| **User Story** | US-E6 — Como Leitor quero denunciar um comentário ofensivo, e como Bibliotecário quero rever os comentários denunciados e decidir mantê-los ou removê-los, para que as avaliações se mantenham respeitosas. |
| **Ator** | Leitor (denuncia), Bibliotecário (modera) |
| **Caso de uso** | UC30, UC31 |
| **Descrição** | Um leitor denuncia um comentário; o bibliotecário revê os comentários denunciados e decide mantê-los ou removê-los. |
| **Pré-condições** | O comentário está publicado; o utilizador tem sessão iniciada. |
| **Origem** | Enunciado §2; CL-52, CL-53, CL-54 |

**Regras de negócio**
- **RN-28.1** Um leitor só denuncia o mesmo comentário uma vez; não pode denunciar o seu próprio.
- **RN-28.2** As denúncias não escondem o comentário: ele continua visível até o bibliotecário decidir. *(CL-52, CL-54)*
- **RN-28.3** "Remover" apaga só o texto; as estrelas continuam a contar para a média. *(CL-53; decisão do grupo)*
- **RN-28.4** Só bibliotecários moderam.

**Critérios de aceitação**
- **CA-28.1** Dado um comentário com 2 denúncias, quando recebe a 3.ª, então continua visível para os leitores e aparece na lista de moderação com 3 denúncias.
- **CA-28.2** Dado um comentário denunciado, quando o bibliotecário escolhe "Manter", então as denúncias ficam `Resolvida` e o comentário sai da lista de moderação.
- **CA-28.3** Dado um comentário denunciado, quando o bibliotecário escolhe "Remover", então o texto deixa de existir e a média do livro não muda.
- **CA-28.4** Dado um leitor que já denunciou o comentário, quando tenta denunciar de novo, então o sistema não permite.
