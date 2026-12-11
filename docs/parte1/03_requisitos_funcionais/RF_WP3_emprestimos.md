# Requisitos funcionais — WP#3 — Empréstimos e reservas

**Responsável:** Guilherme Gomes · **Revisora:** Daniane Souza

> Atualizado a 11/12/2026 com as [respostas do cliente](../05_clarificacoes_cliente/clarificacoes.md). O que ficou ao critério do grupo está marcado como **(decisão do grupo)**.

**Conceitos usados** (ver [modelo de domínio](../01_modelo_dominio/README.md)): Empréstimo, Multa, Dano, Reserva, Exemplar, Regulamento, Leitor, Bibliotecário.
**Diagramas de sequência:** [US12](../../parte2/diagramas_sequencia/US12_requisitar_livro.png) · [US13/US14](../../parte2/diagramas_sequencia/US13_US14_devolver_livro.png)

**Regras transversais a todo o WP#3**
- **RN-T.1** Todas as regras de prazos, limites e multas são aplicadas **no servidor** (funções SQL / Edge Functions), com os valores da tabela Regulamento. A app só mostra o resultado. *(Enunciado: "as regras têm de ser iguais para todos e não podem ser contornadas")*
- **RN-T.2** Um exemplar nunca pode ter mais do que um empréstimo ativo. *(Enunciado: "já aconteceu o mesmo exemplar ficar registado como emprestado a duas pessoas")*
- **RN-T.3** Não há levantamento. O empréstimo começa no momento do pedido na app e assume-se que o leitor vai buscar o livro. Estados do empréstimo: `Emprestado` → `Devolvido`. *(CL-31, CL-32, CL-79)*
- **RN-T.4** Qualquer exemplar `Disponível` pode ser emprestado, seja qual for o estado de conservação (incluindo `Mau`). *(CL-25)*
- **RN-T.5** Os estados de circulação do exemplar são os mesmos do WP#2 (RN-09.3): `Disponível`, `Emprestado`, `Fora de circulação`. *(CL-70)*
- **RN-T.6** Valores do Regulamento: prazo de empréstimo 15 dias; multa 0,15 € por dia, sem valor máximo; máximo de 3 empréstimos ativos e 3 reservas ativas por leitor; 1 prolongamento de 15 dias. *(CL-30, CL-34, CL-35)*
- **RN-T.7** Todas as datas e horas são da hora de Portugal (RNF-R02). As multas são atualizadas por uma tarefa agendada no servidor (pg_cron), todos os dias logo depois da meia-noite (RF-13).

---

### RF-12 — Requisitar um livro

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-12 |
| **User Story** | US12 — Como Leitor quero requisitar um livro na app, para o garantir antes de ir à biblioteca levantá-lo. A requisição só é aceite se houver um exemplar disponível e se eu não tiver livros em atraso, não tiver multas por pagar e tiver no máximo 3 livros requisitados. A data de devolução é-me apresentada. |
| **Ator** | Leitor |
| **Caso de uso** | UC14 |
| **Descrição** | O leitor pede um livro na app; o sistema valida as condições, empresta-lhe um exemplar disponível e indica a data de devolução. |
| **Pré-condições** | O leitor tem sessão iniciada; o livro existe e tem pelo menos um exemplar `Disponível`. |
| **Origem** | Enunciado §2 e §5 (US12); CL-31, CL-32, CL-35, CL-40, CL-71, CL-79 |

**Regras de negócio**
- **RN-12.1** O leitor não pode ter empréstimos em atraso.
- **RN-12.2** O leitor não pode ter multas `Por pagar`.
- **RN-12.3** O leitor só pode requisitar se tiver **menos de 3** empréstimos ativos: nunca pode ter mais de 3. *(CL-35, CL-71)*
- **RN-12.4** Um leitor não pode ter dois exemplares do mesmo livro ao mesmo tempo. *(CL-40)*
- **RN-12.5** O leitor requisita o **livro**; é o sistema que escolhe o exemplar, entre os `Disponível`.
- **RN-12.6** A requisição cria logo o empréstimo `Emprestado` e o exemplar passa a `Emprestado`. *(CL-32)*
- **RN-12.7** Data de devolução = data do pedido + 15 dias (prazo do Regulamento). *(CL-31)*
- **RN-12.8** A escolha do exemplar e a criação do empréstimo acontecem numa única transação, com bloqueio do exemplar (RN-T.2).

**Critérios de aceitação**
- **CA-12.1** Dado um leitor sem atrasos, sem multas e com 0 empréstimos, e um livro com 1 exemplar disponível, quando requisita a 01/03, então o pedido é aceite, o empréstimo fica `Emprestado`, o exemplar passa a `Emprestado` e é mostrada a data de devolução 16/03.
- **CA-12.2** Dado um leitor com um empréstimo em atraso, quando requisita, então o pedido é recusado com a mensagem "Tem livros em atraso".
- **CA-12.3** Dado um leitor com uma multa `Por pagar`, quando requisita, então o pedido é recusado com a mensagem "Tem multas por pagar".
- **CA-12.4** Dado um leitor com 3 empréstimos ativos, quando requisita, então o pedido é recusado com a mensagem "Atingiu o máximo de 3 livros".
- **CA-12.5** Dado um livro com 1 único exemplar disponível, quando dois leitores o requisitam ao mesmo tempo, então exatamente um pedido é aceite e o outro recebe "Sem exemplares disponíveis" com a opção "Reservar".
- **CA-12.6** Dado um pedido feito diretamente à API com a data de devolução alterada, quando é processado, então a data guardada é a calculada pelo servidor.
- **CA-12.7** Dado um livro cujo único exemplar disponível está em estado `Mau`, quando um leitor requisita, então o pedido é aceite com esse exemplar.
- **CA-12.8** Dado um leitor que já tem um exemplar do livro emprestado, quando tenta requisitar o mesmo livro, então o pedido é recusado com "Já tem este livro".

---

### RF-13 — Devolver um livro, com multa por cada dia de atraso

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-13 |
| **User Story** | US13 — Como Leitor quero devolver um livro, para deixar de ser responsável por ele e ficar livre para requisitar outros. Se a devolução estiver atrasada, é calculada uma multa por cada dia de atraso. |
| **Ator** | Bibliotecário (o leitor entrega o livro ao balcão); Tempo (atualização diária das multas) |
| **Caso de uso** | UC20, UC21, UC24 |
| **Descrição** | A multa de um empréstimo em atraso é registada logo no 1.º dia de atraso e aumenta todos os dias. A devolução fica registada quando o bibliotecário confirma a receção do exemplar; nesse momento a multa fica com o valor final e o exemplar é libertado. |
| **Pré-condições** | Existe um empréstimo `Emprestado` para o exemplar; o bibliotecário tem sessão iniciada. |
| **Origem** | Enunciado §2 e §5 (US13); CL-30, CL-33, CL-37, CL-39, CL-72, CL-76 |

**Regras de negócio**
- **RN-13.1** A devolução é registada pelo bibliotecário. A app do leitor não tem nenhum passo de devolução: o leitor vê o resultado em "Os meus empréstimos" (RF-15). *(CL-33)*
- **RN-13.2** Multa = dias de atraso × 0,15 € (valor por dia do Regulamento), acumulável e **sem valor máximo**. *(CL-30)*
- **RN-13.3** O 1.º dia de atraso é o dia seguinte à data de devolução; contam todos os dias de calendário, incluindo fins de semana e dias em que a biblioteca está fechada. *(CL-39)*
- **RN-13.4** A multa fica registada como `Por pagar` logo no 1.º dia de atraso, mesmo antes da devolução, e o valor é atualizado todos os dias pela tarefa agendada (RN-T.7). Na devolução, o valor é recalculado até essa data e deixa de mudar. *(CL-72)*
- **RN-13.5** Estado do exemplar depois da devolução: com dano (RF-14), fica `Fora de circulação`, e as reservas em espera continuam à espera de outro exemplar; sem dano e com reservas `Em espera`, é emprestado ao 1.º da fila (RF-29); sem dano e sem reservas, fica `Disponível`.
- **RN-13.6** O cálculo da multa é feito só no servidor (RN-T.1).
- **RN-13.7** Só existe multa por atraso, mas o tipo de multa é uma enumeração (`TipoMulta`) para se poderem acrescentar outros tipos no futuro. *(CL-38)*
- **RN-13.8** A app não trata livros perdidos: um empréstimo só termina com a devolução. *(CL-76)*

**Critérios de aceitação**
- **CA-13.1** Dado um empréstimo com devolução prevista para hoje, quando é devolvido hoje, então não há multa.
- **CA-13.2** Dado um empréstimo com devolução prevista para ontem, quando é devolvido hoje, então fica uma multa de 0,15 € `Por pagar`.
- **CA-13.3** Dado um empréstimo com 10 dias de atraso, quando é devolvido, então a multa é 1,50 €.
- **CA-13.4** Dado um empréstimo com devolução a sexta-feira, quando é devolvido na segunda-feira seguinte, então contam 3 dias de atraso (sábado, domingo e segunda) e a multa é 0,45 €.
- **CA-13.5** Dado um empréstimo com devolução a 10/03 ainda não devolvido, quando a tarefa diária corre a 11/03, então existe uma multa `Por pagar` de 0,15 €; quando corre a 14/03, a mesma multa passa a 0,60 €.
- **CA-13.6** Dado um empréstimo com 200 dias de atraso, quando é devolvido, então a multa é 30,00 € (não há valor máximo).
- **CA-13.7** Dado um livro com uma reserva em espera, quando um exemplar é devolvido sem dano, então o exemplar fica emprestado ao leitor da reserva e não aparece como disponível.
- **CA-13.8** Dado um código de exemplar sem empréstimo ativo, quando o bibliotecário tenta devolver, então o sistema mostra "Sem empréstimo ativo para este exemplar".

---

### RF-14 — Registar um dano num exemplar devolvido

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-14 |
| **User Story** | US14 — Como Bibliotecário quero registar um dano num exemplar devolvido, com fotografias, retirando-o de circulação, para ter prova do estado em que foi devolvido e não o voltar a emprestar. |
| **Ator** | Bibliotecário |
| **Caso de uso** | UC22 |
| **Descrição** | Durante a devolução, o bibliotecário regista o dano com descrição e fotografias; o exemplar sai de circulação. |
| **Pré-condições** | O bibliotecário está a registar a devolução do exemplar (RF-13). |
| **Origem** | Enunciado §2 ("o bibliotecário regista o dano com fotografias e o exemplar é retirado de circulação"); §5 (US14); CL-38 |

**Regras de negócio**
- **RN-14.1** Entre 1 e 5 fotografias por dano. **(decisão do grupo)**
- **RN-14.2** As fotografias são privadas: só os bibliotecários as veem.
- **RN-14.3** O dano não gera multa: na app só existe multa por atraso (RN-13.7). *(CL-38)*
- **RN-14.4** Um empréstimo tem no máximo um registo de dano.

**Critérios de aceitação**
- **CA-14.1** Dada uma devolução com dano, descrição e 2 fotografias, quando o bibliotecário confirma, então o dano fica registado com 2 fotografias e o exemplar fica `Fora de circulação`.
- **CA-14.2** Dado um dano sem fotografias, quando o bibliotecário tenta confirmar, então o sistema mostra "Adicione pelo menos uma fotografia".
- **CA-14.3** Dadas 5 fotografias, quando o bibliotecário tenta adicionar a 6.ª, então o sistema não permite.
- **CA-14.4** Dado um leitor com sessão iniciada, quando tenta abrir o endereço de uma fotografia de dano, então o acesso é recusado.
- **CA-14.5** Dado um livro com uma reserva em espera, quando o seu exemplar é devolvido com dano, então o exemplar fica `Fora de circulação` e a reserva continua `Em espera`.

---

### RF-15 — Consultar empréstimos ativos e histórico, e prolongar um empréstimo

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-15 |
| **User Story** | US15 — Como Leitor quero ver os meus empréstimos ativos e o meu histórico, e prolongar um empréstimo por mais 15 dias, desde que não esteja em atraso e não haja reservas para esse livro, para controlar os meus prazos e ter mais tempo para ler sem ir à biblioteca. |
| **Ator** | Leitor |
| **Caso de uso** | UC16, UC17 |
| **Descrição** | O leitor vê os seus empréstimos (ativos e passados) e pode pedir o prolongamento de um empréstimo ativo. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Origem** | Enunciado §5 (US15); CL-34, CL-74 |

**Regras de negócio**
- **RN-15.1** Só se prolonga um empréstimo `Emprestado` que não esteja em atraso, e o pedido tem de ser feito até à data de devolução. *(CL-34)*
- **RN-15.2** Não se prolonga se houver pelo menos uma reserva `Em espera` para o livro.
- **RN-15.3** Cada empréstimo pode ser prolongado no máximo 1 vez. *(CL-34)*
- **RN-15.4** O prolongamento soma 15 dias à data de devolução: o empréstimo fica com 30 dias no total. *(CL-74)*
- **RN-15.5** Cada leitor só vê os seus próprios empréstimos (RGPD).
- **RN-15.6** A multa de um empréstimo em atraso é a que está registada no servidor (RN-13.4). A app só a mostra.

**Critérios de aceitação**
- **CA-15.1** Dado um leitor com 2 empréstimos ativos e 5 antigos, quando abre "Os meus empréstimos", então vê 2 ativos e 5 no histórico.
- **CA-15.2** Dado um empréstimo feito a 01/03 (devolução a 16/03), sem atraso e sem reservas, quando o leitor prolonga a 10/03, então a nova data é 31/03.
- **CA-15.3** Dado um empréstimo em atraso, quando o leitor tenta prolongar, então o sistema recusa.
- **CA-15.4** Dado um livro com uma reserva em espera, quando o leitor tenta prolongar, então o sistema recusa.
- **CA-15.5** Dado um empréstimo já prolongado uma vez, quando o leitor tenta prolongar de novo, então o sistema recusa.
- **CA-15.6** Dado o leitor A, quando consulta a API com o identificador de um empréstimo do leitor B, então não obtém dados.
- **CA-15.7** Dado um empréstimo com 4 dias de atraso, quando o leitor abre "Os meus empréstimos", então vê a multa de 0,60 €, registada pelo servidor.

---

### RF-16 — Reservar um livro sem exemplares disponíveis

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-16 |
| **User Story** | US16 — Como Leitor quero reservar um livro sem exemplares disponíveis, entrando numa lista de espera, para o conseguir assim que for devolvido. |
| **Ator** | Leitor |
| **Caso de uso** | UC15 |
| **Descrição** | Quando todos os exemplares estão ocupados, o leitor entra numa lista de espera; quando um exemplar fica disponível, é emprestado automaticamente ao 1.º da fila (RF-29). |
| **Pré-condições** | O leitor tem sessão iniciada; o livro não tem exemplares `Disponível`. |
| **Origem** | Enunciado §2 ("Quando todos os exemplares de um livro estão emprestados, os leitores podem reservá-lo e entrar numa lista de espera"); §5 (US16); CL-35, CL-36, CL-37, CL-75 |

**Regras de negócio**
- **RN-16.1** Só se reserva quando não há exemplares `Disponível`.
- **RN-16.2** Máximo de 3 reservas `Em espera` por leitor. Este limite é separado do limite de 3 empréstimos. *(CL-35, CL-36)*
- **RN-16.3** Não se reserva um livro que o leitor já tem emprestado ou reservado.
- **RN-16.4** Um leitor com multas `Por pagar` não pode reservar: tem de as pagar primeiro. *(CL-75)*
- **RN-16.5** A fila é por ordem de chegada (data e hora da reserva).
- **RN-16.6** Estados da reserva: `Em espera` → `Concluída` (passou a empréstimo) | `Cancelada`. Não há prazo para levantar. *(CL-37)*

**Critérios de aceitação**
- **CA-16.1** Dado um livro com todos os exemplares emprestados, quando o leitor reserva, então a reserva fica `Em espera` com a posição 1 (se for o primeiro).
- **CA-16.2** Dado um livro com 1 exemplar disponível, quando o leitor tenta reservar, então o sistema mostra "Requisitar" em vez de "Reservar".
- **CA-16.3** Dado um leitor com 3 reservas `Em espera`, quando tenta reservar outro livro, então o sistema recusa.
- **CA-16.4** Dado um leitor com uma multa `Por pagar`, quando tenta reservar, então o sistema recusa com "Tem multas por pagar".
- **CA-16.5** Dado um leitor com 3 empréstimos ativos e 0 reservas, quando reserva um livro sem exemplares disponíveis, então a reserva é aceite.

---

### RF-17 — Consultar e cancelar reservas, vendo a posição na fila

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-17 |
| **User Story** | US17 — Como Leitor quero consultar e cancelar as minhas reservas, vendo a minha posição na fila, para saber quanto falta e libertar o lugar se já não quiser o livro. |
| **Ator** | Leitor |
| **Caso de uso** | UC18 |
| **Descrição** | O leitor vê as suas reservas `Em espera` com a posição na fila e pode cancelá-las. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Origem** | Enunciado §5 (US17) |

**Regras de negócio**
- **RN-17.1** A posição é calculada (nº de reservas `Em espera` do mesmo livro criadas antes + 1).
- **RN-17.2** Cada leitor só vê e cancela as suas reservas.
- **RN-17.3** Só se cancela uma reserva `Em espera`. Uma reserva `Concluída` já é um empréstimo e termina com a devolução.

**Critérios de aceitação**
- **CA-17.1** Dadas as reservas de A, B e C (por esta ordem), quando C abre "As minhas reservas", então vê a posição 3.
- **CA-17.2** Dadas as mesmas reservas, quando A cancela, então B passa à posição 1 e C à posição 2.
- **CA-17.3** Dado o leitor B, quando tenta cancelar uma reserva do leitor A pela API, então o pedido é recusado.

---

### RF-29 — Emprestar automaticamente ao 1.º da lista de espera

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-29 |
| **User Story** | US-E3 — Como sistema quero emprestar automaticamente um exemplar que fica disponível ao 1.º leitor da lista de espera, para que as reservas sejam atendidas por ordem. |
| **Ator** | — (sistema) |
| **Caso de uso** | UC19 |
| **Descrição** | Quando um exemplar de um livro com reservas fica disponível, o sistema cria logo o empréstimo para o leitor da reserva mais antiga. |
| **Pré-condições** | Um exemplar ficou `Disponível` (devolução sem dano, novo exemplar ou exemplar de novo em circulação) e o livro tem reservas `Em espera`. |
| **Origem** | Enunciado §2; CL-37 |

**Regras de negócio**
- **RN-29.1** O exemplar é emprestado ao leitor da reserva `Em espera` mais antiga do livro; a reserva fica `Concluída` e liga-se ao empréstimo criado. *(CL-37)*
- **RN-29.2** Data de devolução = data em que o exemplar ficou disponível + 15 dias (o empréstimo começa nesse momento). *(CL-37)*
- **RN-29.3** Se o 1.º da fila não cumprir as condições do RF-12 (multas `Por pagar` ou 3 empréstimos ativos), a sua reserva continua `Em espera` e o exemplar passa à reserva seguinte. **(decisão do grupo)**
- **RN-29.4** A atribuição acontece na mesma transação que liberta o exemplar (RN-T.2).

**Critérios de aceitação**
- **CA-29.1** Dadas as reservas de A (1.º) e B (2.º), quando um exemplar é devolvido sem dano a 05/03, então é criado um empréstimo de A com devolução a 20/03, a reserva de A fica `Concluída` e B passa à posição 1.
- **CA-29.2** Dada uma reserva de A com uma multa `Por pagar` e uma reserva de B sem pendências, quando um exemplar fica disponível, então o exemplar é emprestado a B e A continua `Em espera` na posição 1.
- **CA-29.3** Dado um livro com uma reserva em espera, quando o bibliotecário adiciona um novo exemplar, então o exemplar é logo emprestado ao leitor da reserva.

---

### RF-30 — Marcar uma multa como paga

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-30 |
| **User Story** | US-E4 — Como Bibliotecário quero marcar uma multa como paga, para que o leitor volte a poder requisitar e reservar. |
| **Ator** | Bibliotecário |
| **Caso de uso** | UC23 |
| **Descrição** | O bibliotecário regista que uma multa foi paga (o pagamento em si é feito por um componente de terceiros). |
| **Pré-condições** | Existe uma multa `Por pagar`. |
| **Origem** | Enunciado §2 (Fora do âmbito); CL-73 |

**Regras de negócio**
- **RN-30.1** Só bibliotecários alteram o estado de pagamento de uma multa.
- **RN-30.2** O bibliotecário não pode perdoar nem alterar o valor de uma multa: só a marca como paga ou não paga (por exemplo, para corrigir um engano). *(CL-73)*
- **RN-30.3** Só se marca como paga uma multa de um empréstimo já devolvido, porque antes disso o valor ainda está a aumentar. **(decisão do grupo)**

**Critérios de aceitação**
- **CA-30.1** Dada uma multa `Por pagar` de um empréstimo devolvido, quando o bibliotecário a marca como paga, então fica `Paga` com a data e o leitor deixa de estar bloqueado por multas (RN-12.2, RN-16.4).
- **CA-30.2** Dada uma multa marcada como paga por engano, quando o bibliotecário a marca como não paga, então volta a `Por pagar`.
- **CA-30.3** Dado um empréstimo ainda em atraso, quando o bibliotecário tenta marcar a multa como paga, então o sistema recusa com "Registe primeiro a devolução".
- **CA-30.4** Dado um leitor, quando tenta marcar a sua multa como paga pela API, então o pedido é recusado.
