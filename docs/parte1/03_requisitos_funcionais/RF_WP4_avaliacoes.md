# Requisitos funcionais — WP#4 — Avaliações

**Responsável:** Daniel Souza · **Revisor:** Diogo Santos

> Regras marcadas com **(proposta)** dependem de uma clarificação ainda sem resposta do cliente (ver [clarificações](../05_clarificacoes_cliente/clarificacoes.md) e [análise das regras em falta](../05_clarificacoes_cliente/analise_regras_em_falta.md)).

**Conceitos usados** (ver [modelo de domínio](../01_modelo_dominio/README.md)): Avaliação, Denúncia, MarcaçãoÚtil, Leitor, Livro.

---

### RF-18 — Avaliar um livro ao devolvê-lo

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-18 |
| **User Story** | US18 — Como Leitor quero avaliar um livro ao devolvê-lo, com uma classificação de 1 a 5 estrelas e um comentário opcional, para ajudar outros leitores a escolher o que ler. |
| **Ator** | Leitor |
| **Descrição** | Depois de devolver um livro, o leitor dá uma classificação de 1 a 5 estrelas e, se quiser, escreve um comentário. |
| **Pré-condições** | O leitor tem sessão iniciada e tem pelo menos um empréstimo `Devolvido` desse livro. |
| **Pós-condições** | A avaliação fica publicada; a média e o número de avaliações do livro são atualizados. |
| **Origem** | Enunciado §2 (*"não quer comentários ofensivos nem avaliações de quem nunca requisitou o livro"*) e §5 (US18); CL-50, CL-51, CL-52 |

**Cenário principal**
1. Após a devolução (ou em "Os meus empréstimos › Histórico"), o leitor escolhe "Avaliar".
2. O sistema mostra as estrelas (1 a 5) e o campo de comentário.
3. O leitor escolhe as estrelas e, opcionalmente, escreve um comentário.
4. O sistema verifica, no servidor, que o leitor já devolveu o livro e que o comentário não tem linguagem ofensiva.
5. O sistema publica a avaliação.

**Cenários secundários**
- **4.1** O leitor nunca devolveu o livro: a opção "Avaliar" não aparece e o servidor recusa pedidos diretos.
- **4.2** O comentário tem palavras da lista proibida: o sistema recusa e pede para reformular.
- **4.3** O leitor já avaliou o livro: o sistema abre a avaliação existente para alterar (RF-19).

**Regras de negócio**
- **RN-18.1** Só avalia quem tem pelo menos um empréstimo `Devolvido` do livro.
- **RN-18.2** Uma avaliação por leitor e por livro. **(proposta, CL-50)**
- **RN-18.3** Pode avaliar-se logo na devolução ou mais tarde. **(proposta, CL-51)**
- **RN-18.4** Classificação obrigatória (inteiro de 1 a 5); comentário opcional, até 1000 caracteres.
- **RN-18.5** Filtro de linguagem ofensiva no servidor, antes de publicar. **(proposta, CL-52)**

**Critérios de aceitação**
- **CA-18.1** Dado um leitor que devolveu o livro, quando o avalia com 4 estrelas sem comentário, então a avaliação fica publicada e a média do livro é atualizada.
- **CA-18.2** Dado um leitor que nunca requisitou o livro, quando envia uma avaliação diretamente à API, então o pedido é recusado.
- **CA-18.3** Dada uma classificação de 0 ou 6, quando é enviada, então é recusada.
- **CA-18.4** Dado um comentário com uma palavra da lista proibida, quando o leitor publica, então o sistema mostra "O comentário contém linguagem não permitida".
- **CA-18.5** Dado um leitor que já avaliou o livro, quando tenta criar outra avaliação, então o sistema abre a existente.

---

### RF-19 — Alterar ou eliminar uma avaliação

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-19 |
| **User Story** | US19 — Como Leitor quero alterar ou eliminar uma avaliação prévia, para corrigir a minha opinião ou retirá-la. |
| **Ator** | Leitor |
| **Descrição** | O autor de uma avaliação altera as estrelas e/ou o comentário, ou elimina a avaliação. |
| **Pré-condições** | O leitor tem sessão iniciada e é o autor da avaliação. |
| **Pós-condições** | A avaliação fica alterada ou deixa de existir; a média é recalculada. |
| **Origem** | Enunciado §5 (US19) |

**Regras de negócio**
- **RN-19.1** Só o autor pode alterar ou eliminar a sua avaliação.
- **RN-19.2** Ao alterar, aplica-se de novo o filtro de linguagem (RN-18.5).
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
| **Descrição** | No detalhe do livro (RF-10), o sistema mostra a média, o total de avaliações e os comentários, com escolha da ordenação. |
| **Pré-condições** | O livro existe. |
| **Pós-condições** | Nenhuma (consulta). |
| **Origem** | Enunciado §5 (US20) |

**Regras de negócio**
- **RN-20.1** Média com uma casa decimal; sem avaliações, mostra "Ainda sem avaliações".
- **RN-20.2** Ordenação: "Mais recentes" (data) ou "Mais úteis" (nº de marcações útil, depois data).
- **RN-20.3** Comentários ocultos ou removidos pela moderação não aparecem (RF-28), mas as estrelas contam para a média. **(proposta)**
- **RN-20.4** Lista paginada (10 comentários de cada vez).

**Critérios de aceitação**
- **CA-20.1** Dadas as avaliações 5, 4 e 3, quando o leitor abre o detalhe, então vê "4,0 (3 avaliações)".
- **CA-20.2** Dados dois comentários, um com 5 marcações útil e outro com 1, quando o leitor ordena por "Mais úteis", então o de 5 aparece primeiro.
- **CA-20.3** Dado um comentário oculto por denúncias, quando o leitor vê a lista, então esse comentário não aparece.

---

### RF-21 — Marcar uma avaliação de outro leitor como útil

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-21 |
| **User Story** | US21 — Como Leitor quero marcar uma avaliação de outro leitor como útil, para as melhores avaliações aparecerem primeiro. |
| **Ator** | Leitor |
| **Descrição** | O leitor marca (ou desmarca) uma avaliação como útil. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condições** | O contador de "útil" da avaliação é atualizado. |
| **Origem** | Enunciado §5 (US21); CL-55 |

**Regras de negócio**
- **RN-21.1** Uma marcação por leitor e por avaliação; pode ser retirada. **(proposta, CL-55)**
- **RN-21.2** Não se pode marcar a própria avaliação como útil. **(proposta, CL-55)**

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
| **Descrição** | O sistema mostra os 5 livros com melhor média num período escolhido, com filtro opcional por género. |
| **Pré-condições** | Nenhuma. |
| **Pós-condições** | Nenhuma (consulta). |
| **Origem** | Enunciado §5 (US22); CL-56, CL-57 |

**Regras de negócio**
- **RN-22.1** Períodos: último mês, último ano ou intervalo de datas personalizado. **(proposta, CL-56)**
- **RN-22.2** Contam as avaliações feitas dentro do período (data da avaliação). **(proposta, CL-57)**
- **RN-22.3** Só entram livros com pelo menos 3 avaliações no período. **(proposta, CL-56)**
- **RN-22.4** Desempate: mais avaliações; depois a avaliação mais recente.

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
| **Descrição** | Um leitor denuncia um comentário; com várias denúncias o comentário fica oculto; o bibliotecário decide mantê-lo ou removê-lo. |
| **Pré-condições** | O comentário está publicado; o utilizador tem sessão iniciada. |
| **Pós-condições** | **Denúncia:** registada. **Moderação:** o comentário volta a `Publicado` ou fica `Removido`; as denúncias ficam resolvidas. |
| **Origem** | Enunciado §2; CL-52, CL-53, CL-54 |

**Cenário principal**
1. O leitor escolhe "Denunciar" num comentário e indica o motivo.
2. O sistema regista a denúncia.
3. Ao atingir o limite de denúncias, o sistema oculta o comentário (`Oculto (em revisão)`).
4. O bibliotecário abre "Comentários denunciados" e vê o comentário, o autor e os motivos.
5. O bibliotecário escolhe "Manter" ou "Remover".
6. O sistema aplica a decisão e fecha as denúncias.

**Regras de negócio**
- **RN-28.1** Um leitor só denuncia o mesmo comentário uma vez; não pode denunciar o seu próprio.
- **RN-28.2** Com 3 denúncias, o comentário fica oculto até ser revisto. **(proposta, CL-54)**
- **RN-28.3** "Remover" apaga só o texto; as estrelas continuam a contar para a média. **(proposta, CL-53)**
- **RN-28.4** Só bibliotecários moderam.

**Critérios de aceitação**
- **CA-28.1** Dado um comentário com 2 denúncias, quando recebe a 3.ª, então deixa de ser visível para os leitores e aparece na lista de moderação.
- **CA-28.2** Dado um comentário oculto, quando o bibliotecário escolhe "Manter", então volta a ser visível.
- **CA-28.3** Dado um comentário oculto, quando o bibliotecário escolhe "Remover", então o texto deixa de existir e a média do livro não muda.
- **CA-28.4** Dado um leitor que já denunciou o comentário, quando tenta denunciar de novo, então o sistema não permite.
