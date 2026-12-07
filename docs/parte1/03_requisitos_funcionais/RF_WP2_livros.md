# Requisitos funcionais — WP#2 — Livros e exemplares

**Responsável:** Daniane Souza · **Revisor:** Guilherme Gomes

> Regras marcadas com **(proposta)** dependem de uma clarificação ainda sem resposta do cliente (ver [clarificações](../05_clarificacoes_cliente/clarificacoes.md) e [análise das regras em falta](../05_clarificacoes_cliente/analise_regras_em_falta.md)). Quando a resposta chegar, atualiza-se a regra e retira-se a marca.

**Conceitos usados** (ver [modelo de domínio](../01_modelo_dominio/README.md)): Livro, Autor, Género, Exemplar, FonteBibliográfica, OrigemDoDado.

**Numeração dos cenários secundários:** o número indica o passo do cenário principal onde acontece (ex.: 4.1 = alternativa ao passo 4). Nos RF com mais do que um cenário principal, o número leva antes a letra do cenário (ex.: A3.1 = passo 3 de "Adicionar exemplar").

**Estados do exemplar** (iguais no WP#3): conservação `Novo`, `Bom`, `Razoável`, `Mau`; circulação `Disponível`, `Requisitado`, `Emprestado`, `Guardado para reserva`, `Fora de circulação`.

---

### RF-06 — Registar um livro

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-06 |
| **User Story** | US6 — Como Bibliotecário quero registar um livro (ISBN, título, género, descrição, autor(es) e capa), para que fique disponível no catálogo. O ISBN tem de ser válido e único. |
| **Ator** | Bibliotecário |
| **Descrição** | O sistema permite ao bibliotecário criar um livro novo no catálogo, com ISBN, título, género, descrição, um ou mais autores e capa. |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condições** | O livro fica guardado no catálogo, sem exemplares, e passa a aparecer nas pesquisas. |
| **Origem** | Enunciado §2 e §5 (US6); CL-20, CL-24 |

**Cenário principal**
1. O bibliotecário escolhe "Registar livro".
2. O sistema mostra o formulário de registo.
3. O bibliotecário introduz o ISBN.
4. O sistema valida o ISBN e preenche os restantes campos a partir das fontes bibliográficas (inclui RF-07).
5. O bibliotecário confirma ou corrige os dados, escolhe o género e os autores, e escolhe ou altera a capa.
6. O bibliotecário confirma o registo.
7. O sistema guarda o livro e mostra o seu detalhe (RF-10).

**Cenários secundários**
- **4.1** O ISBN é inválido: o sistema mostra "ISBN inválido" junto ao campo e não avança.
- **4.2** Já existe um livro com esse ISBN: o sistema avisa e oferece abrir o livro existente.
- **4.3** Nenhuma fonte conhece o ISBN: o sistema avisa e o bibliotecário preenche os campos à mão.
- **5.1** O autor não existe no catálogo: o bibliotecário escreve o nome e o autor é criado quando o livro for guardado.
- **5.2** O género pretendido não existe na lista: o bibliotecário acrescenta-o e fica disponível para todos os livros.
- **6.1** Falta um campo obrigatório: o sistema assinala o campo e não guarda.

**Regras de negócio**
- **RN-06.1** O ISBN é obrigatório e tem de ter um dígito de controlo válido (ISBN-10 ou ISBN-13). **(proposta, CL-20)**
- **RN-06.2** O ISBN é guardado sempre em formato ISBN-13; um ISBN-10 é convertido antes de ser guardado. **(proposta, CL-20)**
- **RN-06.3** Não podem existir dois livros com o mesmo ISBN-13. Esta regra é garantida no servidor, e não só na app.
- **RN-06.4** São obrigatórios o título, o género e pelo menos um autor; a descrição e a capa são opcionais.
- **RN-06.5** Um livro tem exatamente um género. **(proposta, CL-24)**
- **RN-06.6** Só bibliotecários podem registar livros.
- **RN-06.7** Os géneros vêm de uma lista guardada na base de dados. A lista começa com valores iniciais (Romance, Policial, Ficção científica, Fantasia, Infantil, Juvenil, Poesia, Teatro, História, Biografia, Ciência, Técnico) e só os bibliotecários a podem aumentar. **(proposta, CL-24)**
- **RN-06.8** Um autor novo é criado no próprio registo do livro, com o nome vindo das fontes (RN-07.5) ou escrito à mão. Não há um ecrã separado para gerir autores.

**Critérios de aceitação**
- **CA-06.1** Dado o ISBN `978-0-306-40615-7`, quando o bibliotecário o introduz, então o sistema aceita-o como válido.
- **CA-06.2** Dado o ISBN `978-0-306-40615-8` (dígito de controlo errado), quando o bibliotecário o introduz, então o sistema mostra "ISBN inválido" e não permite guardar.
- **CA-06.3** Dado o ISBN-10 `0-306-40615-2`, quando o livro é guardado, então fica registado com o ISBN-13 `9780306406157`.
- **CA-06.4** Dado que já existe um livro com o ISBN `9780306406157`, quando o bibliotecário tenta registar outro livro com `0-306-40615-2`, então o sistema recusa o registo e indica o livro existente.
- **CA-06.5** Dado um formulário sem autor, quando o bibliotecário confirma, então o sistema não guarda e assinala o campo "Autor(es)".
- **CA-06.6** Dado um utilizador com papel Leitor, quando tenta registar um livro (pela app ou diretamente pela API), então o pedido é recusado.
- **CA-06.7** Dado um autor "Ana Teixeira" que ainda não existe, quando o bibliotecário o escreve e guarda o livro, então o autor fica criado e ligado ao livro.
- **CA-06.8** Dada a base de dados acabada de criar, quando o bibliotecário abre o registo, então a lista de géneros já tem os valores iniciais.

---

### RF-07 — Preencher os dados do livro a partir do ISBN em várias fontes

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-07 |
| **User Story** | US7 — Como Bibliotecário quero introduzir apenas o ISBN e ver o título, os autores, a descrição e a capa preenchidos a partir de múltiplas fontes bibliográficas, para registar livros mais depressa e sem erros. |
| **Ator** | Bibliotecário; Catálogos bibliográficos (Google Books, Open Library) |
| **Descrição** | A partir de um ISBN válido, o sistema consulta várias fontes bibliográficas públicas, combina os resultados, preenche o título, os autores, a descrição e a capa, indica de que fonte veio cada dado e deixa o bibliotecário corrigir. |
| **Pré-condições** | O bibliotecário está no registo (RF-06) ou na atualização (RF-08) de um livro e introduziu um ISBN válido. |
| **Pós-condições** | Os campos ficam preenchidos com a indicação da fonte; ao guardar, a origem de cada campo fica registada (OrigemDoDado). |
| **Origem** | Enunciado §2 ("combinar a informação das várias fontes, indicar de onde veio cada dado e permitir ao bibliotecário corrigir"; "admite acrescentar outras fontes no futuro"); CL-21, CL-22, CL-23 |

**Cenário principal**
1. O bibliotecário introduz um ISBN válido.
2. O sistema consulta todas as fontes ativas ao mesmo tempo.
3. O sistema combina os resultados por campo, segundo a prioridade de cada fonte.
4. O sistema preenche o título, os autores, a descrição e a capa, e mostra junto a cada campo a fonte de onde veio (ex.: "Capa · Open Library").
5. O bibliotecário pode, para cada campo, escolher a versão de outra fonte ou editar o valor à mão.
6. O bibliotecário continua o registo (RF-06, passo 5).

**Cenários secundários**
- **2.1** Uma fonte não responde em 5 s ou dá erro: o sistema continua com as restantes e indica qual falhou.
- **2.2** Nenhuma fonte conhece o ISBN: o sistema informa e deixa os campos vazios para preenchimento manual.
- **2.3** Sem ligação à internet: o sistema informa e permite preencher à mão.
- **5.1** O bibliotecário edita um campo: a origem desse campo passa a "Bibliotecário".

**Regras de negócio**
- **RN-07.1** As fontes são consultadas no servidor (Edge Function), e não diretamente pela app.
- **RN-07.2** Prioridade por campo **(proposta, CL-21)**: capa → a de maior resolução; descrição → a mais longa (simplificação: assume-se que a descrição mais longa é a mais completa); título e autores → Google Books, depois Open Library.
- **RN-07.3** Cada campo preenchido guarda a fonte e a data de obtenção; um campo editado à mão fica com a origem "Bibliotecário". **(proposta, CL-22)**
- **RN-07.4** Acrescentar uma nova fonte não obriga a alterar a lógica de combinação nem os ecrãs (só se regista a nova fonte com a sua prioridade).
- **RN-07.5** Os autores devolvidos pelas fontes são comparados com os já existentes; se houver um parecido, o sistema sugere-o em vez de criar um autor novo.

**Critérios de aceitação**
- **CA-07.1** Dado um ISBN conhecido pelo Google Books e pela Open Library, quando o bibliotecário o introduz, então o título, os autores, a descrição e a capa ficam preenchidos e cada um mostra a fonte de origem.
- **CA-07.2** Dado que a Open Library tem uma capa de maior resolução que o Google Books, quando os dados são combinados, então a capa preenchida é a da Open Library.
- **CA-07.3** Dado que só a Open Library conhece o ISBN, quando o bibliotecário o introduz, então os campos são preenchidos só com dados dessa fonte.
- **CA-07.4** Dado que o Google Books não responde, quando o bibliotecário introduz o ISBN, então o sistema preenche com a Open Library e mostra "Google Books indisponível".
- **CA-07.5** Dado um ISBN que nenhuma fonte conhece, quando o bibliotecário o introduz, então o sistema mostra "Livro não encontrado nas fontes" e os campos ficam editáveis.
- **CA-07.6** Dado um campo preenchido pela fonte, quando o bibliotecário o altera e guarda, então a origem desse campo fica "Bibliotecário".
- **CA-07.7** Dada uma nova fonte configurada, quando um ISBN é consultado, então essa fonte é usada sem alterações ao código da app.

---

### RF-08 — Atualizar os dados de um livro, incluindo a capa

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-08 |
| **User Story** | US8 — Como Bibliotecário quero atualizar os dados de um livro, incluindo a capa, para corrigir erros e manter o catálogo atualizado. |
| **Ator** | Bibliotecário |
| **Descrição** | O sistema permite alterar o título, o género, a descrição, os autores e a capa de um livro existente. |
| **Pré-condições** | O bibliotecário tem sessão iniciada e o livro existe. |
| **Pós-condições** | Os dados do livro ficam atualizados; a capa antiga é substituída no armazenamento. |
| **Origem** | Enunciado §5 (US8) |

**Cenário principal**
1. O bibliotecário abre o detalhe do livro (RF-10) e escolhe "Editar".
2. O sistema mostra o formulário com os dados atuais e a origem de cada campo.
3. O bibliotecário altera os campos pretendidos e, se quiser, escolhe uma nova capa (galeria, câmara ou fontes bibliográficas).
4. O bibliotecário confirma.
5. O sistema valida, guarda e mostra o detalhe atualizado.

**Cenários secundários**
- **3.1** O bibliotecário pede "Atualizar a partir das fontes": o sistema executa RF-07 e mostra as diferenças antes de substituir.
- **3.2** A imagem escolhida não é JPG, PNG ou WebP, ou não fica abaixo do tamanho máximo depois de comprimida (RN-08.5): o sistema recusa e explica porquê.
- **3.3** O livro ainda não tem exemplares e o ISBN está errado: o bibliotecário corrige o ISBN (RN-08.1).
- **5.1** Outro bibliotecário alterou o livro entretanto: o sistema avisa e mostra os dados mais recentes.

**Regras de negócio**
- **RN-08.1** O ISBN só pode ser alterado enquanto o livro não tiver exemplares; o novo ISBN segue as regras RN-06.1 a RN-06.3. Depois de existir um exemplar, o ISBN fica fixo. Não existe "remover livro": um livro com exemplares fica sempre no catálogo, para manter o histórico (RN-09.5). **(proposta, CL-28)**
- **RN-08.2** As mesmas regras de obrigatoriedade de RF-06 (RN-06.4, RN-06.5).
- **RN-08.3** A capa é comprimida antes do envio e guardada no armazenamento de capas, que é de leitura pública.
- **RN-08.4** Só bibliotecários podem alterar livros.
- **RN-08.5** A capa é comprimida na app até 500 KB antes do envio, e a miniatura usada nas listas tem até 30 KB (RNF-P01). Uma imagem que não fique abaixo de 500 KB é recusada.
- **RN-08.6** Se o livro foi alterado por outro bibliotecário depois de o formulário ser aberto, a gravação é recusada no servidor e o sistema mostra os dados mais recentes.

**Critérios de aceitação**
- **CA-08.1** Dado um livro existente, quando o bibliotecário altera o título e guarda, então o novo título aparece no detalhe e nas pesquisas.
- **CA-08.2** Dado um livro com capa, quando o bibliotecário escolhe uma nova imagem e guarda, então o detalhe mostra a nova capa e a antiga deixa de estar guardada.
- **CA-08.3** Dada uma imagem em formato não suportado, quando o bibliotecário a escolhe, então o sistema mostra "Formato não suportado" e mantém a capa atual.
- **CA-08.4** Dado um livro com pelo menos um exemplar, quando o bibliotecário abre a edição, então o campo ISBN não é editável.
- **CA-08.5** Dado um utilizador Leitor, quando tenta alterar um livro (pela app ou pela API), então o pedido é recusado.
- **CA-08.6** Dado um livro sem exemplares registado com o ISBN errado, quando o bibliotecário o corrige para `978-0-306-40615-7`, então o livro fica com o ISBN-13 `9780306406157`.
- **CA-08.7** Dado um livro cuja descrição mudou numa fonte, quando o bibliotecário pede "Atualizar a partir das fontes", então vê a descrição atual e a nova lado a lado, e nada muda até confirmar.
- **CA-08.8** Dados dois bibliotecários a editar o mesmo livro, quando o segundo guarda depois do primeiro, então o sistema recusa a gravação do segundo, avisa e mostra os dados gravados pelo primeiro.

---

### RF-09 — Registar exemplares e retirar um exemplar de circulação

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-09 |
| **User Story** | US9 — Como Bibliotecário quero registar exemplares de um livro (código e estado de conservação) e retirar um exemplar de circulação, para saber quantas cópias há para emprestar e não emprestar as que estão em mau estado. |
| **Ator** | Bibliotecário |
| **Descrição** | O sistema permite acrescentar exemplares físicos a um livro, cada um com código próprio e estado de conservação, e retirar um exemplar de circulação. |
| **Pré-condições** | O bibliotecário tem sessão iniciada e o livro existe. |
| **Pós-condições** | **Registar:** o exemplar fica `Disponível` para requisição. **Retirar:** o exemplar fica `Fora de circulação` e deixa de poder ser requisitado. |
| **Origem** | Enunciado §2 ("cada exemplar tem um código próprio e um estado de conservação"; "o exemplar é retirado de circulação"); §5 (US9); CL-25, CL-26, CL-27, CL-70 |

**Cenário principal A — adicionar exemplar**
1. No detalhe do livro, o bibliotecário escolhe "Adicionar exemplar".
2. O sistema propõe um código para o exemplar.
3. O bibliotecário confirma ou altera o código e escolhe o estado de conservação.
4. O sistema guarda o exemplar com o estado de circulação `Disponível`.

**Cenário principal R — retirar de circulação**
1. No detalhe do livro, o bibliotecário escolhe um exemplar e "Retirar de circulação".
2. O sistema pede o motivo (dano, perda, abate…) e confirmação.
3. O sistema muda o estado de circulação para `Fora de circulação`.

**Cenário principal V — voltar a pôr em circulação**
1. No detalhe do livro, o bibliotecário escolhe um exemplar `Fora de circulação` e "Voltar a pôr em circulação".
2. O bibliotecário indica o estado de conservação atual.
3. O sistema muda o exemplar para `Disponível`, ou para `Guardado para reserva` se houver reservas em espera (como na devolução, RN-13.4 do WP#3).

**Cenários secundários**
- **A3.1** O código já existe: o sistema avisa e pede outro.
- **R1.1** O exemplar está `Requisitado`, `Emprestado` ou `Guardado para reserva`: o sistema não permite retirá-lo e indica porquê.
- **R3.1** Depois de retirar o exemplar, o livro fica sem nenhum exemplar em circulação e tem reservas em espera: o sistema avisa o bibliotecário de quantas reservas estão à espera. As reservas mantêm-se na fila até um exemplar voltar a circulação ou ser registado.

**Regras de negócio**
- **RN-09.1** O código do exemplar é único em toda a biblioteca. Por defeito é gerado (ex.: ISBN + nº sequencial), mas pode ser alterado. A unicidade é garantida no servidor (restrição única na base de dados), e não só na app, para não haver códigos repetidos com dois bibliotecários ao mesmo tempo. **(proposta, CL-26)**
- **RN-09.2** Estados de conservação: `Novo`, `Bom`, `Razoável`, `Mau`. **(proposta, CL-25)**
- **RN-09.3** Estados de circulação: `Disponível`, `Requisitado`, `Emprestado`, `Guardado para reserva`, `Fora de circulação`. Neste WP, só se passa de `Disponível` para `Fora de circulação` e de volta (os outros estados são geridos pelo WP#3). **(proposta, CL-70)**
- **RN-09.4** Um exemplar fora de circulação pode voltar a circulação (ex.: depois de reparado), com o estado de conservação atualizado. **(proposta, CL-27)**
- **RN-09.5** Um exemplar não se apaga: retira-se de circulação, para manter o histórico de empréstimos.
- **RN-09.6** Só exemplares em estado `Novo`, `Bom` ou `Razoável` podem ser requisitados. Um exemplar em estado `Mau` continua `Disponível` no catálogo, mas não é escolhido na requisição (RF-12) nem conta como disponível no detalhe do livro. O bibliotecário decide se o repara ou o retira de circulação. **(proposta, CL-25)**

**Critérios de aceitação**
- **CA-09.1** Dado um livro sem exemplares, quando o bibliotecário regista um exemplar com o estado "Bom", então o livro passa a ter 1 exemplar `Disponível`.
- **CA-09.2** Dado um exemplar com o código `9780306406157-01`, quando o bibliotecário tenta registar outro com o mesmo código, então o sistema recusa.
- **CA-09.3** Dado um exemplar `Disponível`, quando o bibliotecário o retira de circulação, então o estado passa a `Fora de circulação` e o exemplar deixa de contar como disponível no detalhe do livro.
- **CA-09.4** Dado um exemplar `Emprestado`, quando o bibliotecário tenta retirá-lo de circulação, então o sistema recusa e mostra "Exemplar emprestado".
- **CA-09.5** Dado um exemplar `Fora de circulação`, quando um leitor tenta requisitar o livro e não há outro exemplar disponível, então a requisição não usa esse exemplar.
- **CA-09.6** Dado um livro com um único exemplar, em estado `Mau` e `Disponível`, quando um leitor abre o detalhe, então vê "0 disponíveis" e o botão "Reservar".
- **CA-09.7** Dado um exemplar `Fora de circulação` de um livro sem reservas, quando o bibliotecário o volta a pôr em circulação com o estado "Bom", então o exemplar fica `Disponível`.
- **CA-09.8** Dado o mesmo exemplar, mas com uma reserva em espera para o livro, quando o bibliotecário o volta a pôr em circulação, então o exemplar fica `Guardado para reserva` e a reserva passa a `Disponível para levantamento`.
- **CA-09.9** Dado um livro com um único exemplar, em estado `Mau`, e uma reserva em espera, quando o bibliotecário retira o exemplar de circulação, então o sistema avisa "1 reserva em espera sem exemplares em circulação" e a reserva continua na fila.

---

### RF-10 — Ver o detalhe de um livro pelo ISBN

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-10 |
| **User Story** | US10 — Como Leitor ou Bibliotecário quero ver o detalhe de um livro dado o seu ISBN, para saber do que trata e se há exemplares disponíveis. |
| **Ator** | Leitor, Bibliotecário (também disponível para quem não tem sessão) |
| **Descrição** | O sistema mostra a informação completa de um livro, a partir do seu ISBN ou de uma pesquisa. |
| **Pré-condições** | O livro existe no catálogo. |
| **Pós-condições** | Nenhuma (consulta). |
| **Origem** | Enunciado §2 ("O catálogo é público"); §5 (US10) |

**Cenário principal**
1. O utilizador introduz um ISBN ou escolhe um livro numa pesquisa (RF-11).
2. O sistema mostra: capa, título, autores, género, descrição, ISBN, número de exemplares disponíveis e a classificação média com o número de avaliações (WP#4).
3. Se o utilizador for Leitor, o sistema mostra a ação "Requisitar" (há exemplares disponíveis) ou "Reservar" (não há) (WP#3).
4. Se o utilizador for Bibliotecário, o sistema mostra também a lista de exemplares (código, estado de conservação e de circulação), a origem de cada dado e as ações "Editar" e "Adicionar exemplar".

**Cenários secundários**
- **1.1** O ISBN não existe no catálogo: o sistema mostra "Livro não encontrado".
- **1.2** O ISBN é inválido: o sistema mostra "ISBN inválido".
- **2.1** O livro não tem capa: o sistema mostra uma imagem genérica.
- **2.2** Sem ligação à internet: o sistema mostra os dados guardados em cache, se existirem, e indica que podem estar desatualizados.
- **3.1** O utilizador não tem sessão iniciada: o sistema mostra o detalhe na mesma, com o botão "Entrar para requisitar" no lugar de "Requisitar" e "Reservar". Ao tocar, abre o início de sessão ou o registo.

**Regras de negócio**
- **RN-10.1** O detalhe do livro é público: não exige sessão para consulta (enunciado §2: "O catálogo é público"). Requisitar e reservar exigem sessão de Leitor.
- **RN-10.2** Um leitor (ou quem não tem sessão) nunca vê os códigos dos exemplares nem quem os tem emprestados. Isto é garantido no servidor: para eles, a API só devolve o número de exemplares disponíveis.
- **RN-10.3** O ISBN pode ser introduzido em formato ISBN-10 ou ISBN-13, com ou sem hífens.

**Critérios de aceitação**
- **CA-10.1** Dado o livro com ISBN `9780306406157` com 2 exemplares disponíveis em 3, quando um leitor abre o detalhe, então vê "2 disponíveis" e o botão "Requisitar".
- **CA-10.2** Dado um livro com todos os exemplares emprestados, quando um leitor abre o detalhe, então vê o botão "Reservar" em vez de "Requisitar".
- **CA-10.3** Dado o mesmo livro, quando um bibliotecário abre o detalhe, então vê a lista dos 3 exemplares com o código e os dois estados.
- **CA-10.4** Dado o ISBN-10 `0-306-40615-2`, quando é pesquisado, então abre o detalhe do livro `9780306406157`.
- **CA-10.5** Dado um ISBN que não existe, quando é pesquisado, então o sistema mostra "Livro não encontrado".
- **CA-10.6** Dado um utilizador sem sessão, quando abre o detalhe de um livro, então vê os dados do livro e o botão "Entrar para requisitar".
- **CA-10.7** Dado um leitor com sessão, quando pede os exemplares de um livro diretamente à API, então recebe só o número de exemplares disponíveis, sem códigos nem dados de empréstimos.

---

### RF-11 — Pesquisar livros por género, título ou autor

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-11 |
| **User Story** | US11 — Como Leitor quero pesquisar livros por género, por título ou por autor, para encontrar depressa o que quero ler. |
| **Ator** | Leitor (também disponível para o Bibliotecário e para quem não tem sessão) |
| **Descrição** | O sistema permite procurar livros do catálogo por texto (título, autor ou ISBN) e filtrar por género. |
| **Pré-condições** | Nenhuma (o catálogo é público). |
| **Pós-condições** | Nenhuma (consulta). |
| **Origem** | Enunciado §2 ("organizados por género"; "O catálogo é público"); §5 (US11) |

**Cenário principal**
1. O utilizador abre o catálogo.
2. O utilizador escreve um texto (título, autor ou ISBN) e/ou escolhe um género.
3. O sistema mostra os livros que correspondem, com capa pequena, título, autores e disponibilidade.
4. O utilizador escolhe um livro e o sistema mostra o detalhe (RF-10).

**Cenários secundários**
- **3.1** Sem resultados: o sistema mostra "Nenhum livro encontrado" e sugere limpar os filtros.
- **3.2** Mais resultados do que cabem numa página: o sistema carrega mais à medida que o utilizador desce na lista.
- **3.3** Sem ligação à internet: o sistema informa e mostra os últimos resultados em cache, se existirem.

**Regras de negócio**
- **RN-11.1** A pesquisa por texto procura no título e nos nomes dos autores, sem distinguir maiúsculas/minúsculas nem acentos (ex.: "camoes" encontra "Camões"). Se o texto for um ISBN válido (10 ou 13 dígitos, com ou sem hífens), o sistema abre logo o detalhe desse livro (RF-10).
- **RN-11.5** A pesquisa funciona sem sessão iniciada (RN-10.1).
- **RN-11.2** O filtro por género pode ser combinado com a pesquisa por texto.
- **RN-11.3** Os resultados são paginados (20 por página) e as capas da lista são miniaturas, para poupar dados móveis.
- **RN-11.4** Os resultados aparecem por ordem de relevância e depois por título. **(proposta)**

**Critérios de aceitação**
- **CA-11.1** Dado o livro "Os Lusíadas" de "Luís de Camões", quando o leitor pesquisa "lusiadas", então o livro aparece nos resultados.
- **CA-11.2** Dado o mesmo livro, quando o leitor pesquisa "camoes", então o livro aparece nos resultados.
- **CA-11.3** Dado o filtro "Policial", quando o leitor pesquisa sem texto, então só aparecem livros do género Policial.
- **CA-11.4** Dado o filtro "Policial" e o texto "Christie", quando o leitor pesquisa, então só aparecem livros policiais de autores com "Christie" no nome.
- **CA-11.5** Dada uma pesquisa com 45 resultados, quando o leitor abre a lista, então vê os primeiros 20 e os seguintes carregam ao descer.
- **CA-11.6** Dada uma pesquisa sem resultados, quando termina, então o sistema mostra "Nenhum livro encontrado".
- **CA-11.7** Dado o texto `0-306-40615-2`, quando o utilizador pesquisa, então abre o detalhe do livro `9780306406157`.
- **CA-11.8** Dado um utilizador sem sessão, quando pesquisa "lusiadas", então vê os resultados.
