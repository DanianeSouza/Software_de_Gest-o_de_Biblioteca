# Descrição dos casos de uso

**Responsável:** Daniel Souza (Design) · **Revisor:** Diogo Santos · Diagrama e resumo: [README.md](README.md)

**Formato.** As descrições seguem o formato dos slides *Requisitos e Modelação* do docente (exemplo *UC05 Comprar Produto*): **ator principal, user story de origem, pré-condições, pós-condição e requisitos**; **fluxo principal** numerado; e **fluxos alternativos** identificados pelo passo onde começam. Do Larman (*Applying UML and Patterns*, cap. 6) aproveitámos quatro regras:

- **Numeração dos alternativos:** `3a` é uma alternativa ao passo 3 e `*a` pode acontecer em qualquer passo. Cada alternativo diz primeiro a condição, de forma que o sistema a consiga detetar, e depois a resposta.
- **Estilo curto e centrado na intenção:** os fluxos dizem *o que* o ator e o sistema fazem, não *como* (sem botões, ecrãs ou SQL).
- **Ator secundário:** sistemas externos que prestam um serviço (catálogos bibliográficos, FCM); o **Tempo** é ator dos casos iniciados pelo próprio sistema.
- **Clarificações em aberto:** cada caso indica as perguntas ao cliente (CL-xx) que ainda o podem alterar. Os valores marcados **(proposta)** aguardam resposta.

Os **requisitos** de cada caso juntam o RF e os RNF que o afetam diretamente (o equivalente aos "requisitos especiais" do Larman).

---

## Acesso

### UC01 — Registar-se

**Responsável:** Diogo Santos (WP#1)

| Ator e condições | |
|---|---|
| **Ator principal** | Visitante (passa a Leitor) |
| **User Story** | US-E1 |
| **Pré-condições** | O visitante não tem sessão iniciada. |
| **Pós-condição** | Conta criada com o papel Leitor, número de leitor único e consentimento registado com a data; sessão iniciada. |
| **Requisitos** | RF-31 · RNF-F04, RNF-F05, RNF-U01 |

**Fluxo principal**
1. O visitante pede para criar conta.
2. O sistema mostra os dados pedidos e a política de privacidade.
3. O visitante indica nome, email, telemóvel, data de nascimento e palavra-passe, e aceita o tratamento de dados.
4. O sistema valida os dados no servidor, cria a conta com o papel Leitor e gera o número de leitor.
5. O sistema inicia a sessão e mostra o menu do Leitor.

**Fluxos alternativos**
- *3a.* O visitante não aceita o tratamento de dados: o sistema não deixa avançar.
- *4a.* O email já está registado: o sistema informa e sugere recuperar a palavra-passe.
- *4b.* A idade é inferior a 13 anos: o sistema informa que o registo é feito na biblioteca, com o encarregado de educação **(proposta)**.
- *4c.* Há dados inválidos: o sistema assinala os campos e não cria a conta.

**Clarificações em aberto:** CL-01, CL-02, CL-10, CL-77

### UC02 — Iniciar sessão

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor, Bibliotecário |
| **User Story** | US-E2 |
| **Pré-condições** | O utilizador tem conta. |
| **Pós-condição** | Sessão iniciada; o menu mostrado corresponde ao papel do utilizador. |
| **Requisitos** | RF-32 · RNF-F03 |

**Fluxo principal**
1. O utilizador indica o email e a palavra-passe.
2. O sistema valida as credenciais e obtém o papel do utilizador.
3. O sistema mostra o menu do papel (Leitor ou Bibliotecário).

**Fluxos alternativos**
- *2a.* As credenciais estão erradas: o sistema mostra uma mensagem genérica, sem dizer qual dos campos falhou.
- *2b.* Sem rede: o sistema informa e mantém o que foi escrito.

---

## WP#1 — Leitores

### UC03 — Gerir dados pessoais, fotografia e interesses

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US1 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | Dados, fotografia e géneros de interesse atualizados. |
| **Requisitos** | RF-01 · RNF-F01, RNF-P01 |

**Fluxo principal**
1. O leitor abre o seu perfil.
2. O sistema mostra os dados pessoais, a fotografia e os géneros de interesse.
3. O leitor altera os dados, a fotografia e/ou os interesses.
4. O sistema valida os dados, comprime a fotografia (≤ 500 KB), guarda-a no armazenamento privado e confirma.

**Fluxos alternativos**
- *3a.* O leitor tenta alterar o número de leitor ou o papel: o sistema não permite.
- *4a.* Há dados inválidos: o sistema assinala os campos e não guarda.
- *4b.* O envio da fotografia falha: o sistema guarda os restantes dados e avisa.

**Clarificações em aberto:** CL-10, CL-11, CL-15

### UC04 — Consultar sugestões de livros

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US4 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | O leitor vê sugestões de livros dos seus géneros de interesse. |
| **Requisitos** | RF-04 |

**Fluxo principal**
1. O leitor pede sugestões.
2. O sistema seleciona até 10 livros dos seus géneros de interesse que ainda não requisitou, ordenados pela classificação média **(proposta)**.
3. O sistema mostra as sugestões.

**Fluxos alternativos**
- *2a.* O leitor não tem interesses: o sistema mostra o Top 5 geral e convida-o a escolher interesses (UC03).

**Clarificações em aberto:** CL-12

### UC05 — Eliminar conta

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US5 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | Conta eliminada; dados pessoais e fotografia apagados; histórico e avaliações anonimizados; reservas canceladas; sessão terminada. |
| **Requisitos** | RF-05 · RNF-F04, RNF-U07, RNF-R03 |

**Fluxo principal**
1. O leitor pede para eliminar a conta.
2. O sistema verifica que o leitor não tem empréstimos ativos, requisições por levantar nem multas por pagar.
3. O sistema explica o que é apagado e o que fica anónimo, e pede a palavra-passe.
4. O leitor confirma com a palavra-passe.
5. O sistema cancela as reservas, apaga os dados pessoais e a fotografia, anonimiza o histórico e as avaliações e elimina a conta, numa só operação.
6. O sistema termina a sessão e confirma.

**Fluxos alternativos**
- *2a.* O leitor tem pendências: o sistema recusa e lista-as (ex.: "Tem 1 livro por devolver") **(proposta)**.
- *4a.* A palavra-passe está errada: o sistema não elimina e permite tentar de novo.
- *4b.* O leitor desiste: nada muda.

**Clarificações em aberto:** CL-13, CL-14

### UC06 — Consultar leitor por número

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US2 |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condição** | O bibliotecário vê o detalhe do leitor. |
| **Requisitos** | RF-02 · RNF-F01 |

**Fluxo principal**
1. O bibliotecário indica o número de leitor.
2. O sistema mostra os dados e a fotografia do leitor, os empréstimos ativos, as requisições por levantar, as reservas e as multas.

**Fluxos alternativos**
- *2a.* O número não existe: o sistema mostra "Leitor não encontrado".

### UC07 — Pesquisar leitores

**Responsável:** Diogo Santos

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US3 |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condição** | O bibliotecário encontra o leitor pretendido. |
| **Requisitos** | RF-03 · RNF-P01 |

**Fluxo principal**
1. O bibliotecário indica parte do nome, do telemóvel ou do email.
2. O sistema mostra os leitores correspondentes.
3. O bibliotecário escolhe um leitor e o sistema mostra o seu detalhe (UC06).

**Fluxos alternativos**
- *2a.* Não há resultados: o sistema mostra "Nenhum leitor encontrado".

---

## WP#2 — Livros e exemplares

### UC08 — Pesquisar livros

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US11 |
| **Pré-condições** | Nenhuma (o catálogo é público). |
| **Pós-condição** | O leitor vê os livros que correspondem à pesquisa. |
| **Requisitos** | RF-11 · RNF-F02, RNF-P01, RNF-P03, RNF-R06 |

**Fluxo principal**
1. O leitor indica parte do título ou do nome de um autor e/ou escolhe um género.
2. O sistema mostra os livros correspondentes, com capa em miniatura, título, autores e disponibilidade. A pesquisa ignora maiúsculas e acentos.
3. O leitor escolhe um livro e o sistema mostra o seu detalhe (UC09).

**Fluxos alternativos**
- *1a.* O texto é um ISBN válido: o sistema abre logo o detalhe desse livro (UC09).
- *2a.* Não há resultados: o sistema mostra "Nenhum livro encontrado".
- *2b.* Sem rede: o sistema mostra os últimos resultados guardados e a hora em que foram obtidos.
- *\*b.* O utilizador não tem sessão: a pesquisa funciona na mesma (o catálogo é público).

### UC09 — Ver detalhe de livro

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor, Bibliotecário |
| **User Story** | US10 |
| **Pré-condições** | Nenhuma (o catálogo é público). |
| **Pós-condição** | O utilizador vê o detalhe do livro. |
| **Requisitos** | RF-10 · RNF-F02 |

**Fluxo principal**
1. O utilizador indica o ISBN (10 ou 13 dígitos, com ou sem hífens) ou escolhe um livro na pesquisa.
2. O sistema mostra capa, título, autores, género, descrição, exemplares disponíveis (sem contar os que estão em mau estado) e classificação média.
3. O sistema mostra ao leitor a opção "Requisitar", se houver exemplares, ou "Reservar", se não houver.

**Fluxos alternativos**
- *1a.* O ISBN é inválido ou não existe: o sistema mostra a mensagem correspondente.
- *3a.* O utilizador é bibliotecário: o sistema mostra também a lista de exemplares e as ações de gestão. Um leitor nunca vê os códigos dos exemplares nem quem os tem.
- *3b.* O utilizador não tem sessão: o sistema mostra o detalhe com o botão "Entrar para requisitar".

### UC10 — Registar livro

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US6 |
| **Pré-condições** | O bibliotecário tem sessão iniciada. |
| **Pós-condição** | Livro registado no catálogo com ISBN-13 único, título, género, pelo menos um autor e a origem de cada dado; ainda sem exemplares. |
| **Requisitos** | RF-06 · RNF-U06, RNF-R04 |

**Fluxo principal**
1. O bibliotecário indica o ISBN.
2. O sistema valida o dígito de controlo e converte um ISBN-10 em ISBN-13.
3. O sistema verifica que o ISBN ainda não está registado.
4. O sistema obtém os dados nas fontes bibliográficas (**«include» UC11**).
5. O sistema mostra os dados preenchidos e a fonte de cada um.
6. O bibliotecário confirma ou corrige os dados e escolhe o género, os autores e a capa.
7. O sistema guarda o livro e mostra o seu detalhe (UC09).

**Fluxos alternativos**
- *2a.* O ISBN é inválido: o sistema indica o erro e não avança.
- *3a.* O ISBN já está registado: o sistema oferece abrir o livro existente.
- *5a.* Nenhuma fonte conhece o ISBN: o bibliotecário preenche os dados à mão.
- *6a.* O bibliotecário altera um campo: a origem desse campo passa a "Bibliotecário".
- *7a.* Faltam campos obrigatórios (título, género ou autor): o sistema assinala-os.
- *7b.* Outro bibliotecário registou o mesmo ISBN entretanto: o sistema recusa e mostra o livro existente.

**Clarificações em aberto:** CL-20, CL-21, CL-22, CL-23, CL-24

**Diagrama de sequência:** US6/US7 (Parte 2)

### UC11 — Obter dados por ISBN

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário (através de UC10 ou UC12) · **ator secundário:** Catálogos bibliográficos |
| **User Story** | US7 |
| **Pré-condições** | Existe um ISBN válido. |
| **Pós-condição** | Os campos encontrados ficam preenchidos, cada um com a fonte e a data de obtenção. |
| **Requisitos** | RF-07 · RNF-R04, RNF-P04, RNF-S04, RNF-IF01 |

**Fluxo principal**
1. O sistema envia o ISBN ao servidor.
2. O servidor consulta todas as fontes ativas em paralelo.
3. O servidor combina os resultados campo a campo, segundo a prioridade das fontes.
4. O sistema devolve título, autores, descrição e capa, com a fonte de cada campo.

**Fluxos alternativos**
- *2a.* Uma fonte não responde em 5 s ou dá erro: o servidor continua com as restantes e indica qual falhou.
- *2b.* Nenhuma fonte conhece o ISBN: os campos ficam vazios.
- *3a.* Um autor devolvido é parecido com um que já existe: o sistema sugere o existente.

**Clarificações em aberto:** CL-21, CL-22

**Relações:** incluído por UC10 e UC12

### UC12 — Atualizar livro

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US8 |
| **Pré-condições** | O livro existe; o bibliotecário tem sessão iniciada. |
| **Pós-condição** | Dados e/ou capa do livro atualizados, com a origem de cada campo. |
| **Requisitos** | RF-08 · RNF-P01 |

**Fluxo principal**
1. O bibliotecário pede para editar um livro.
2. O sistema mostra os dados atuais e a origem de cada campo.
3. O bibliotecário altera os campos e/ou a capa.
4. O sistema valida as mesmas regras do registo, comprime a nova capa e guarda.

**Fluxos alternativos**
- *2a.* O bibliotecário pede para atualizar a partir das fontes: o sistema obtém os dados (UC11) e mostra as diferenças para ele escolher.
- *3a.* O bibliotecário tenta alterar o ISBN: o sistema não permite.
- *4a.* A imagem não tem um formato suportado: o sistema recusa-a.

**Clarificações em aberto:** CL-28

### UC13 — Gerir exemplares e retirar de circulação

**Responsável:** Daniane Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US9 |
| **Pré-condições** | O livro existe; o bibliotecário tem sessão iniciada. |
| **Pós-condição** | Exemplar registado como `Disponível`, ou retirado de circulação com o motivo registado. |
| **Requisitos** | RF-09 |

**Fluxo principal**
1. O bibliotecário pede para adicionar um exemplar a um livro.
2. O sistema propõe um código único.
3. O bibliotecário confirma o código e indica o estado de conservação.
4. O sistema guarda o exemplar como `Disponível` e atualiza o número de exemplares disponíveis.

**Fluxos alternativos**
- *1a.* O bibliotecário retira um exemplar `Disponível` de circulação e indica o motivo: o sistema muda-o para `Fora de circulação`.
  - *1a1.* O exemplar está requisitado, emprestado ou guardado para reserva: o sistema não permite e indica porquê.
- *1b.* O bibliotecário volta a pôr um exemplar em circulação: o exemplar volta a `Disponível` **(proposta)**.
- *3a.* O código já existe: o sistema recusa.

Um exemplar nunca é apagado, para manter o histórico de empréstimos.

**Clarificações em aberto:** CL-25, CL-26, CL-27, CL-70

---

## WP#3 — Empréstimos e reservas

### UC14 — Requisitar livro

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US12 |
| **Pré-condições** | O leitor tem sessão iniciada; o livro tem exemplares disponíveis. |
| **Pós-condição** | Requisição registada para um único exemplar, que passa a `Requisitado`; o leitor sabe até quando levantar e a data prevista de devolução. |
| **Requisitos** | RF-12 · RNF-R01, RNF-R02, RNF-R03, RNF-P05, RNF-U06 |

**Fluxo principal**
1. O leitor escolhe um livro e pede para o requisitar.
2. O sistema pede confirmação e mostra o prazo para levantar.
3. O leitor confirma.
4. O sistema valida no servidor que o leitor não tem livros em atraso nem multas por pagar, tem menos de 3 livros requisitados ou emprestados e ainda não tem este livro.
5. O sistema reserva um exemplar disponível que não esteja em mau estado e regista a requisição, numa só operação.
6. O sistema mostra a confirmação: levantar até 48 h e a data de devolução prevista.

**Fluxos alternativos**
- *4a.* O leitor não cumpre uma condição: o sistema recusa e indica o motivo (ex.: "Tem uma multa por pagar").
- *5a.* Já não há exemplares disponíveis (outro leitor ficou com o último): o sistema informa e oferece reservar (**«extend» UC15**).
- *\*a.* Sem rede: o sistema informa e não regista a requisição.

**Clarificações em aberto:** CL-31, CL-32, CL-35, CL-40, CL-71, CL-79

**Diagrama de sequência:** US12 (Parte 2)

### UC15 — Reservar livro

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US16 |
| **Pré-condições** | O leitor tem sessão iniciada; o livro não tem exemplares disponíveis. |
| **Pós-condição** | Reserva `Em espera` registada com a data e hora do pedido; o leitor vê a sua posição na fila. |
| **Requisitos** | RF-16 · RNF-R02 |

**Fluxo principal**
1. O leitor pede para reservar o livro.
2. O sistema valida no servidor que o leitor tem menos de 3 reservas ativas e ainda não tem este livro requisitado, emprestado ou reservado.
3. O sistema regista a reserva `Em espera`.
4. O sistema mostra a posição do leitor na fila.

**Fluxos alternativos**
- *2a.* O leitor atingiu o limite de reservas ou já tem o livro: o sistema recusa e indica o motivo.
- *2b.* Entretanto ficou um exemplar disponível: o sistema sugere requisitar (UC14).

**Clarificações em aberto:** CL-36, CL-75

**Relações:** «extend» UC14 (quando não há exemplares disponíveis)

### UC16 — Consultar empréstimos e histórico

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US15 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | O leitor vê os seus empréstimos ativos e o histórico. |
| **Requisitos** | RF-15 · RNF-F01, RNF-R06 |

**Fluxo principal**
1. O leitor pede para ver os seus empréstimos.
2. O sistema mostra os empréstimos ativos (data de devolução, dias que faltam ou dias de atraso, multa estimada) e o histórico dos devolvidos.

**Fluxos alternativos**
- *2a.* O leitor não tem empréstimos: o sistema mostra uma lista vazia com ligação ao catálogo.
- *2b.* Sem rede: o sistema mostra a última versão guardada.
- *2c.* O leitor quer mais tempo com um livro: **«extend» UC17**.

### UC17 — Prolongar empréstimo

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US15 |
| **Pré-condições** | O leitor tem um empréstimo `Emprestado`. |
| **Pós-condição** | Data prevista de devolução = data anterior + 15 dias; número de prolongamentos atualizado. |
| **Requisitos** | RF-15 · RNF-R02 |

**Fluxo principal**
1. O leitor pede para prolongar um empréstimo ativo.
2. O sistema valida no servidor que o empréstimo não está em atraso, que não há reservas para o livro e que ainda não foi prolongado.
3. O sistema soma 15 dias à data de devolução.
4. O sistema mostra a nova data.

**Fluxos alternativos**
- *2a.* O empréstimo está em atraso, há reservas ou já foi prolongado: o sistema recusa e indica o motivo.

**Clarificações em aberto:** CL-34, CL-74

**Relações:** «extend» UC16

### UC18 — Consultar e cancelar reservas

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US17 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | O leitor vê as suas reservas; a reserva cancelada sai da fila. |
| **Requisitos** | RF-17 · RNF-U07 |

**Fluxo principal**
1. O leitor pede para ver as suas reservas.
2. O sistema mostra cada reserva com o estado e a posição na fila, ou o prazo para levantar.
3. O leitor cancela uma reserva e confirma.
4. O sistema cancela a reserva e as posições dos outros leitores atualizam-se.

**Fluxos alternativos**
- *3a.* O leitor desiste na confirmação: nada muda.
- *4a.* A reserva estava `Disponível para levantamento`: o exemplar passa ao seguinte da fila ou fica `Disponível`.

### UC19 — Confirmar levantamento

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US-E3 |
| **Pré-condições** | O leitor tem uma requisição, ou uma reserva disponível, dentro do prazo. |
| **Pós-condição** | Empréstimo e exemplar `Emprestado`; data prevista de devolução = levantamento + 15 dias; a reserva, se existir, fica `Concluída`. |
| **Requisitos** | RF-29 · RNF-R02, RNF-IF03 |

**Fluxo principal**
1. O bibliotecário identifica o leitor (UC06) ou o código do exemplar.
2. O sistema mostra as requisições e reservas por levantar desse leitor.
3. O bibliotecário confirma a entrega do exemplar.
4. O sistema regista o levantamento e calcula no servidor a data de devolução.
5. O sistema mostra a data de devolução.

**Fluxos alternativos**
- *2a.* A requisição expirou: não aparece (foi cancelada pelo UC24).
- *3a.* O exemplar entregue não é o requisitado: o sistema avisa e não confirma.
- *3b.* É uma reserva e o leitor deixou de cumprir as condições (atrasos, multas por pagar, limite de 3 livros): o sistema recusa e indica o motivo; a reserva mantém-se disponível até ao fim do prazo.
- *4a.* Bónus: o leitor recebe a notificação com a data de devolução (UC34).

**Clarificações em aberto:** CL-31, CL-33

### UC20 — Devolver livro

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário (o leitor entrega o livro ao balcão) |
| **User Story** | US13 |
| **Pré-condições** | Existe um empréstimo `Emprestado` do exemplar. |
| **Pós-condição** | Empréstimo `Devolvido` com a data; multa registada se houve atraso; exemplar `Disponível`, guardado para o 1.º da fila de reservas ou fora de circulação. |
| **Requisitos** | RF-13 · RNF-R02, RNF-R03 |

**Fluxo principal**
1. O bibliotecário indica o código do exemplar.
2. O sistema mostra o empréstimo: leitor, datas e dias de atraso.
3. O bibliotecário confirma a devolução.
4. O sistema calcula a multa (**«include» UC21**).
5. O sistema regista a devolução e liberta o exemplar.
6. O sistema mostra o resumo: data, dias de atraso e multa.

**Fluxos alternativos**
- *2a.* Não há empréstimo ativo para o exemplar: o sistema informa e nada é registado.
- *3a.* O exemplar está danificado: **«extend» UC22**.
- *5a.* Há reservas em espera para o livro: o exemplar fica guardado para o 1.º da fila, cuja reserva passa a `Disponível para levantamento`. Se o exemplar tiver dano, fica fora de circulação e as reservas continuam à espera de outro exemplar.
- *6a.* O leitor quer avaliar o livro: **«extend» UC25**.

**Clarificações em aberto:** CL-33, CL-39, CL-72, CL-76

**Diagrama de sequência:** US13/US14 (Parte 2)

### UC21 — Calcular multa

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | — (passo do UC20) |
| **User Story** | US13 |
| **Pré-condições** | Uma devolução está a ser registada. |
| **Pós-condição** | Se houve atraso, multa `Por pagar` do tipo `Atraso` associada ao empréstimo. |
| **Requisitos** | RF-13 · RNF-R02, RNF-S05 |

**Fluxo principal**
1. O servidor conta os dias de atraso: dias de calendário desde o dia seguinte à data prevista até à devolução.
2. O servidor calcula o valor: dias × valor por dia do Regulamento, até ao valor máximo.
3. O servidor regista a multa `Por pagar`.

**Fluxos alternativos**
- *1a.* Não há atraso: não é registada multa.

**Clarificações em aberto:** CL-30, CL-39, CL-72, CL-73

**Relações:** incluído por UC20

### UC22 — Registar dano com fotografias

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US14 |
| **Pré-condições** | Uma devolução está a ser registada (UC20). |
| **Pós-condição** | Dano registado com descrição e 1 a 5 fotografias privadas; exemplar `Fora de circulação`. |
| **Requisitos** | RF-14 · RNF-F01, RNF-P01, RNF-R03 |

**Fluxo principal**
1. O bibliotecário indica que o exemplar está danificado.
2. O bibliotecário descreve o dano e junta 1 a 5 fotografias.
3. O sistema comprime as fotografias e guarda-as no armazenamento privado.
4. O sistema regista o dano e retira o exemplar de circulação.
5. A devolução continua (UC20, passo 4).

**Fluxos alternativos**
- *2a.* Não há fotografias, ou há mais de 5: o sistema não avança.
- *3a.* O envio falha: o sistema permite repetir sem perder a descrição nem as fotografias.

**Clarificações em aberto:** CL-38

**Relações:** «extend» UC20 (quando o exemplar está danificado)

### UC23 — Marcar multa como paga

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US-E4 |
| **Pré-condições** | O leitor tem uma multa `Por pagar`; o pagamento foi feito no componente de terceiros. |
| **Pós-condição** | Multa `Paga`, com a data e o bibliotecário registados; o leitor deixa de estar bloqueado por multas. |
| **Requisitos** | RF-30 |

**Fluxo principal**
1. O bibliotecário abre o detalhe do leitor (UC06).
2. O bibliotecário escolhe uma multa por pagar e marca-a como paga.
3. O sistema regista a data e o bibliotecário e muda a multa para `Paga`.

**Fluxos alternativos**
- *2a.* A multa já está paga: o sistema não a deixa voltar a `Por pagar`.

**Clarificações em aberto:** CL-73

### UC24 — Expirar requisições e reservas

**Responsável:** Guilherme Gomes

| Ator e condições | |
|---|---|
| **Ator principal** | Tempo |
| **User Story** | US-E5 |
| **Pré-condições** | Há requisições ou reservas disponíveis com o prazo de 48 h ultrapassado. |
| **Pós-condição** | Requisições `Cancelado` e reservas `Expirada`; cada exemplar passa ao seguinte da fila ou fica `Disponível`. |
| **Requisitos** | RF-12, RF-16 · RNF-R02, RNF-R03 |

**Fluxo principal**
1. De hora a hora **(proposta)**, o sistema procura requisições e reservas fora de prazo (48 h corridas, na hora de Lisboa).
2. O sistema cancela as requisições e expira as reservas.
3. Para cada exemplar libertado, o sistema guarda-o para o 1.º da fila de reservas ou devolve-o a `Disponível`.

**Fluxos alternativos**
- *3a.* Bónus: o leitor seguinte da fila é notificado (UC36).

**Clarificações em aberto:** CL-32, CL-37, CL-79

---

## WP#4 — Avaliações

### UC25 — Avaliar livro

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US18 |
| **Pré-condições** | O leitor tem sessão iniciada e já devolveu este livro pelo menos uma vez. |
| **Pós-condição** | Avaliação publicada (uma por leitor e por livro); média e número de avaliações do livro atualizados. |
| **Requisitos** | RF-18 · RNF-R02 |

**Fluxo principal**
1. O leitor pede para avaliar o livro, no fim da devolução ou no histórico.
2. O leitor dá de 1 a 5 estrelas e, se quiser, escreve um comentário.
3. O sistema valida no servidor que o leitor devolveu o livro e ainda não o avaliou.
4. O sistema verifica o comentário contra uma lista de palavras ofensivas.
5. O sistema publica a avaliação e mostra a nova média.

**Fluxos alternativos**
- *3a.* O leitor nunca devolveu o livro: o sistema recusa.
- *3b.* O leitor já avaliou o livro: o sistema abre a avaliação existente (UC26).
- *4a.* O comentário tem linguagem ofensiva: o sistema recusa e pede para reformular.

**Clarificações em aberto:** CL-50, CL-51, CL-52

**Relações:** «extend» UC20 (no fim da devolução)

### UC26 — Alterar ou eliminar avaliação

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US19 |
| **Pré-condições** | O leitor tem uma avaliação do livro. |
| **Pós-condição** | Avaliação alterada ou eliminada; média do livro recalculada. |
| **Requisitos** | RF-19 |

**Fluxo principal**
1. O leitor abre a sua avaliação e altera as estrelas e/ou o comentário.
2. O sistema volta a aplicar o filtro de linguagem.
3. O sistema guarda e recalcula a média do livro.

**Fluxos alternativos**
- *1a.* O leitor elimina a avaliação e confirma: o sistema elimina-a e recalcula a média.
- *1b.* O comentário foi removido pelo bibliotecário: o sistema não deixa reeditá-lo.

Só o autor pode alterar ou eliminar a sua avaliação.

### UC27 — Marcar avaliação como útil

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US21 |
| **Pré-condições** | O leitor tem sessão iniciada; a avaliação é de outro leitor. |
| **Pós-condição** | Marcação registada (uma por leitor e por avaliação); contador "útil" atualizado. |
| **Requisitos** | RF-21 |

**Fluxo principal**
1. O leitor marca uma avaliação como útil.
2. O sistema regista a marcação e atualiza o contador.

**Fluxos alternativos**
- *1a.* O leitor já tinha marcado essa avaliação: a marcação é retirada **(proposta)**.
- *1b.* A avaliação é do próprio leitor: o sistema não permite.

**Clarificações em aberto:** CL-55

### UC28 — Consultar avaliações do livro

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US20 |
| **Pré-condições** | Nenhuma (as avaliações publicadas são públicas). |
| **Pós-condição** | O leitor vê a média, o número de avaliações e os comentários publicados. |
| **Requisitos** | RF-20 · RNF-F02, RNF-P01 |

**Fluxo principal**
1. No detalhe do livro (UC09), o leitor pede para ver as avaliações.
2. O sistema mostra a média, o número de avaliações e os comentários publicados.
3. O leitor ordena por "Mais recentes" ou "Mais úteis".

**Fluxos alternativos**
- *2a.* Não há avaliações: o sistema mostra "Ainda sem avaliações".

Comentários ocultos ou removidos não aparecem.

### UC29 — Consultar Top 5

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor, Bibliotecário |
| **User Story** | US22 |
| **Pré-condições** | Nenhuma. |
| **Pós-condição** | O utilizador vê os 5 livros mais bem avaliados no período (e género) escolhido. |
| **Requisitos** | RF-22 |

**Fluxo principal**
1. O utilizador escolhe o período e, se quiser, um género.
2. O sistema calcula a média das avaliações feitas nesse período, considerando só livros com pelo menos 3 avaliações **(proposta)**.
3. O sistema mostra os 5 livros com melhor média.

**Fluxos alternativos**
- *3a.* Há menos de 5 livros elegíveis: o sistema mostra os que houver, ou uma mensagem se não houver nenhum.

**Clarificações em aberto:** CL-56, CL-57

### UC30 — Denunciar comentário

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US-E6 |
| **Pré-condições** | O comentário está publicado e não é do próprio leitor. |
| **Pós-condição** | Denúncia `Pendente` registada; com 3 denúncias, o comentário fica oculto até ser revisto. |
| **Requisitos** | RF-28 |

**Fluxo principal**
1. O leitor denuncia um comentário e escolhe o motivo (ofensivo, spam, fora do tema).
2. O sistema regista a denúncia.
3. O sistema conta as denúncias do comentário; ao chegar a 3 **(proposta)**, oculta-o.
4. O sistema agradece ao leitor.

**Fluxos alternativos**
- *2a.* O leitor já denunciou este comentário: o sistema recusa.

**Clarificações em aberto:** CL-54

### UC31 — Moderar comentários denunciados

**Responsável:** Daniel Souza

| Ator e condições | |
|---|---|
| **Ator principal** | Bibliotecário |
| **User Story** | US-E6 |
| **Pré-condições** | Há denúncias pendentes. |
| **Pós-condição** | Comentário mantido (`Publicado`) ou `Removido`; denúncias `Resolvida`. |
| **Requisitos** | RF-28 · RNF-F03 |

**Fluxo principal**
1. O bibliotecário pede a lista de comentários denunciados.
2. O sistema mostra cada comentário, o autor, o livro e os motivos, primeiro os ocultos.
3. O bibliotecário decide manter ou remover.
4. O sistema aplica a decisão e fecha as denúncias.

**Fluxos alternativos**
- *2a.* Não há denúncias pendentes: o sistema mostra uma lista vazia.
- *3a.* O bibliotecário mantém um comentário oculto: o comentário volta a `Publicado`.

A estrela da avaliação continua a contar para a média mesmo que o comentário seja removido **(proposta)**.

**Clarificações em aberto:** CL-53

---

## WP#5 — Notificações (bónus)

### UC32 — Receber notificações e abrir o ecrã

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor, Bibliotecário · **ator secundário:** Serviço de notificações (FCM) |
| **User Story** | US23 |
| **Pré-condições** | O utilizador autorizou notificações no dispositivo. |
| **Pós-condição** | O utilizador recebe a notificação e consegue abrir o ecrã a que se refere. |
| **Requisitos** | RF-23 · RNF-IF02 |

**Fluxo principal**
1. O sistema envia a notificação, através do FCM, para os dispositivos do utilizador.
2. O dispositivo mostra a notificação, mesmo com a app fechada.
3. O utilizador toca na notificação e a app abre o ecrã respetivo (ex.: empréstimo ou reserva).

**Fluxos alternativos**
- *1a.* O utilizador não autorizou notificações: a notificação fica só na lista de notificações da app.

**Relações:** incluído por UC34, UC35 e UC36

### UC33 — Escolher tipos de notificação

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | Leitor |
| **User Story** | US24 |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condição** | Preferências guardadas; os envios seguintes respeitam-nas. |
| **Requisitos** | RF-24 |

**Fluxo principal**
1. O leitor abre as definições de notificações.
2. O leitor ativa ou desativa os tipos Empréstimos, Lembretes e Reservas.
3. O sistema guarda as preferências.

### UC34 — Notificar empréstimo e devolução

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | — (sistema, após UC19 e UC20) |
| **User Story** | US25 |
| **Pré-condições** | O leitor tem o tipo Empréstimos ativo. |
| **Pós-condição** | O leitor é notificado do empréstimo (com a data de devolução) ou da devolução (com a multa, se existir). |
| **Requisitos** | RF-25 |

**Fluxo principal**
1. Um levantamento é confirmado ou uma devolução é registada.
2. O sistema prepara a mensagem com a data de devolução ou com o resumo e a multa.
3. O sistema envia a notificação (**«include» UC32**).

### UC35 — Enviar lembrete e aviso de atraso

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | Tempo |
| **User Story** | US26 |
| **Pré-condições** | O leitor tem o tipo Lembretes ativo. |
| **Pós-condição** | Cada aviso é enviado uma vez por empréstimo e por data de devolução (depois de um prolongamento, há novo lembrete). |
| **Requisitos** | RF-26 |

**Fluxo principal**
1. Todos os dias às 10h00, hora de Lisboa **(proposta)**, o sistema procura empréstimos com devolução no dia seguinte e empréstimos no 1.º dia de atraso.
2. Para cada um, o sistema envia o lembrete ou o aviso (**«include» UC32**).

**Clarificações em aberto:** CL-60

### UC36 — Notificar disponibilidade da reserva

**Responsável:** Todo o grupo

| Ator e condições | |
|---|---|
| **Ator principal** | Tempo |
| **User Story** | US27 |
| **Pré-condições** | O leitor tem o tipo Reservas ativo. |
| **Pós-condição** | O leitor sabe que pode levantar o livro e quando a reserva expira. |
| **Requisitos** | RF-27 |

**Fluxo principal**
1. Uma reserva passa a `Disponível para levantamento`, ou faltam 12 horas para expirar (verificado de hora a hora).
2. O sistema envia o aviso correspondente (**«include» UC32**).
