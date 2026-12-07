# Requisitos funcionais — WP#3 — Empréstimos e reservas

**Responsável:** Guilherme Gomes · **Revisora:** Daniane Souza

> Regras marcadas com **(proposta)** dependem de uma clarificação ainda sem resposta do cliente (ver [clarificações](../05_clarificacoes_cliente/clarificacoes.md) e [análise das regras em falta](../05_clarificacoes_cliente/analise_regras_em_falta.md)).

**Conceitos usados** (ver [modelo de domínio](../01_modelo_dominio/README.md)): Empréstimo, Multa, Dano, Reserva, Exemplar, Regulamento, Leitor, Bibliotecário.
**Diagramas de sequência:** [US12](../../parte2/diagramas_sequencia/US12_requisitar_livro.png) · [US13/US14](../../parte2/diagramas_sequencia/US13_US14_devolver_livro.png)

**Regras transversais a todo o WP#3**
- **RN-T.1** Todas as regras de prazos, limites e multas são aplicadas **no servidor** (funções SQL / Edge Functions), com os valores da tabela Regulamento. A app só mostra o resultado. *(Enunciado: "as regras têm de ser iguais para todos e não podem ser contornadas")*
- **RN-T.2** Um exemplar nunca pode ter mais do que um empréstimo ativo (requisitado ou emprestado). *(Enunciado: "já aconteceu o mesmo exemplar ficar registado como emprestado a duas pessoas")*
- **RN-T.3** Estados do empréstimo: `Requisitado` → `Emprestado` → `Devolvido`, ou `Requisitado` → `Cancelado`. **(proposta, CL-31, CL-32)**
- **RN-T.4** As expirações (requisição não levantada, RN-12.6; reserva não levantada, RN-16.5) são feitas por uma tarefa agendada no servidor (pg_cron), que corre de hora a hora. As 48 h são horas corridas, contadas na hora de Lisboa (RNF-R07): uma requisição feita à sexta às 18h00 expira no domingo às 18h00. Se a biblioteca fechar ao fim de semana, o cliente pode preferir dias úteis. **(proposta, CL-32, CL-37)**
- **RN-T.5** Só exemplares `Disponível` em estado de conservação `Novo`, `Bom` ou `Razoável` podem ser requisitados ou guardados para uma reserva (RN-09.6 do WP#2).
- **RN-T.6** Os estados de circulação do exemplar são os mesmos do WP#2 (RN-09.3): `Disponível`, `Requisitado`, `Emprestado`, `Guardado para reserva`, `Fora de circulação`.

**Numeração dos cenários secundários:** o número indica o passo do cenário principal onde acontece (ex.: 2.1 = alternativa ao passo 2). Nos RF com dois cenários principais, o número leva antes a letra do cenário (ex.: P2.1 = passo 2 de "Prolongar").

---

### RF-12 — Requisitar um livro

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-12 |
| **User Story** | US12 — Como Leitor quero requisitar um livro na app, para o garantir antes de ir à biblioteca levantá-lo. A requisição só é aceite se houver um exemplar disponível e se eu não tiver livros em atraso, não tiver multas por pagar e tiver no máximo 3 livros requisitados. A data de devolução é-me apresentada. |
| **Ator** | Leitor; Tempo (expiração) |
| **Descrição** | O leitor pede um livro na app; o sistema valida as condições, reserva um exemplar disponível para levantamento e indica a data de devolução. |
| **Pré-condições** | O leitor tem sessão iniciada; o livro existe e tem pelo menos um exemplar que pode ser requisitado (RN-T.5). |
| **Pós-condições** | Existe um empréstimo `Requisitado`; o exemplar passa a `Requisitado`; o leitor vê o prazo para levantar e a data prevista de devolução. |
| **Origem** | Enunciado §2 e §5 (US12); CL-31, CL-32, CL-35, CL-40, CL-71 |

**Cenário principal**
1. No detalhe do livro (RF-10), o leitor escolhe "Requisitar".
2. O sistema verifica, no servidor, as condições do leitor (RN-12.1 a RN-12.4).
3. O sistema escolhe um exemplar disponível do livro e bloqueia-o para este pedido.
4. O sistema cria o empréstimo `Requisitado` e muda o exemplar para `Requisitado`.
5. O sistema calcula o prazo de levantamento e a data prevista de devolução.
6. O sistema mostra ao leitor a confirmação, o prazo para levantar e a data prevista de devolução.

**Cenários secundários**
- **2.1** O leitor tem livros em atraso, multas por pagar ou já tem 3 livros: o sistema recusa e indica o motivo concreto.
- **2.2** O leitor já tem um exemplar deste livro requisitado ou emprestado: o sistema recusa.
- **3.1** Outro leitor ficou com o último exemplar no mesmo instante: o sistema informa que não há exemplares disponíveis e oferece "Reservar" (RF-16).
- **6.1** Sem ligação à internet: o pedido não é feito e o sistema informa.

**Regras de negócio**
- **RN-12.1** O leitor não pode ter empréstimos em atraso.
- **RN-12.2** O leitor não pode ter multas `Por pagar`.
- **RN-12.3** O leitor só pode requisitar se tiver **menos de 3** livros entre requisitados e emprestados (fica com no máximo 3). **(proposta, CL-35, CL-71)**
- **RN-12.4** Um leitor não pode ter dois exemplares do mesmo livro ao mesmo tempo. **(proposta, CL-40)**
- **RN-12.5** O leitor requisita o **livro**; é o sistema que escolhe o exemplar, entre os que podem ser requisitados (RN-T.5).
- **RN-12.6** Prazo para levantar: 48 horas. Passado o prazo, a requisição é cancelada automaticamente (RN-T.4) e o exemplar volta a ficar disponível (ou é guardado para o 1.º da lista de espera). **(proposta, CL-32)**
- **RN-12.7** Os 15 dias contam a partir do levantamento; na requisição a app mostra a data **prevista** ("se levantar hoje, devolve até …"). **(proposta, CL-31)**
- **RN-12.8** A escolha do exemplar e a criação do empréstimo acontecem numa única transação, com bloqueio do exemplar (RN-T.2).

**Critérios de aceitação**
- **CA-12.1** Dado um leitor sem atrasos, sem multas e com 0 livros, e um livro com 1 exemplar disponível, quando requisita, então o pedido é aceite, o exemplar passa a `Requisitado` e é mostrada a data prevista de devolução (hoje + 15 dias).
- **CA-12.2** Dado um leitor com um empréstimo em atraso, quando requisita, então o pedido é recusado com a mensagem "Tem livros em atraso".
- **CA-12.3** Dado um leitor com uma multa `Por pagar`, quando requisita, então o pedido é recusado com a mensagem "Tem multas por pagar".
- **CA-12.4** Dado um leitor com 3 livros requisitados/emprestados, quando requisita, então o pedido é recusado com a mensagem "Atingiu o máximo de 3 livros".
- **CA-12.5** Dado um livro com 1 único exemplar disponível, quando dois leitores o requisitam ao mesmo tempo, então exatamente um pedido é aceite e o outro recebe "Sem exemplares disponíveis" com a opção "Reservar".
- **CA-12.6** Dada uma requisição não levantada, quando passam 48 horas, então, na execução seguinte da tarefa (no máximo 1 hora depois), a requisição fica `Cancelada` e o exemplar volta a `Disponível`.
- **CA-12.8** Dado um livro com 2 exemplares `Disponível`, um em estado `Mau` e outro `Bom`, quando um leitor requisita, então o exemplar escolhido é o que está em estado `Bom`.
- **CA-12.7** Dado um pedido feito diretamente à API com a data de devolução alterada, quando é processado, então a data guardada é a calculada pelo servidor.

---

### RF-13 — Devolver um livro com cálculo de multa por atraso

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-13 |
| **User Story** | US13 — Como Leitor quero devolver um livro, para deixar de ser responsável por ele e ficar livre para requisitar outros. Se a devolução estiver atrasada, é calculada uma multa por cada dia de atraso. |
| **Ator** | Bibliotecário (o leitor entrega o livro ao balcão) |
| **Descrição** | A devolução fica registada quando o bibliotecário confirma a receção do exemplar; o sistema calcula a multa, se houver atraso, e liberta o exemplar. |
| **Pré-condições** | Existe um empréstimo `Emprestado` para o exemplar; o bibliotecário tem sessão iniciada. |
| **Pós-condições** | O empréstimo fica `Devolvido` com a data de devolução; se houver atraso, existe uma multa `Por pagar`; o exemplar fica `Disponível`, `Guardado para reserva` ou, se tiver dano, `Fora de circulação`. |
| **Origem** | Enunciado §2 e §5 (US13); CL-30, CL-33, CL-37, CL-39 |

**Cenário principal**
1. Ao balcão, o bibliotecário lê ou introduz o código do exemplar.
2. O sistema encontra o empréstimo ativo desse exemplar.
3. O bibliotecário confirma a devolução, indicando se o exemplar está danificado.
4. O sistema calcula os dias de atraso e, se houver, cria a multa (RN-13.2).
5. O sistema marca o empréstimo como `Devolvido` e muda o estado do exemplar (RN-13.4).
6. O sistema mostra o resumo: data, dias de atraso e valor da multa.
7. O sistema oferece ao leitor avaliar o livro (RF-18).

**Cenários secundários**
- **2.1** Não existe empréstimo ativo para esse código: o sistema avisa e não regista nada.
- **3.1** O exemplar está danificado: segue-se o registo de dano (RF-14).

**Regras de negócio**
- **RN-13.1** A devolução só fica efetiva quando o bibliotecário a confirma. **(proposta, CL-33)**
- **RN-13.2** Multa = dias de atraso × valor por dia do Regulamento, com um valor máximo. **(proposta, CL-30)**
- **RN-13.3** O 1.º dia de atraso é o dia seguinte à data de devolução prevista; contam dias de calendário. **(proposta, CL-39)**
- **RN-13.4** Estado do exemplar depois da devolução: com dano (RF-14), fica `Fora de circulação`, e as reservas em espera continuam na fila à espera de outro exemplar; sem dano e com reservas `Em espera`, fica `Guardado para reserva` para o 1.º da fila (RF-16); sem dano e sem reservas, fica `Disponível`.
- **RN-13.5** O cálculo da multa é feito só no servidor (RN-T.1).
- **RN-13.6** A devolução só é registada ao balcão. A app do leitor não tem nenhum passo de devolução: o leitor vê o resultado em "Os meus empréstimos" (RF-15).

**Critérios de aceitação**
- **CA-13.1** Dado um empréstimo com devolução prevista para hoje, quando é devolvido hoje, então não é criada multa.
- **CA-13.2** Dado um empréstimo com devolução prevista para ontem e multa de 0,50 €/dia, quando é devolvido hoje, então é criada uma multa de 0,50 € `Por pagar`.
- **CA-13.3** Dado um empréstimo com 10 dias de atraso, quando é devolvido, então a multa é 5,00 €.
- **CA-13.4** Dado um atraso tão grande que ultrapassa o valor máximo, quando é devolvido, então a multa fica no valor máximo.
- **CA-13.5** Dado um livro com uma reserva em espera, quando um exemplar é devolvido, então o exemplar fica `Guardado para reserva` e não aparece como disponível.
- **CA-13.6** Dado um código de exemplar sem empréstimo ativo, quando o bibliotecário tenta devolver, então o sistema mostra "Sem empréstimo ativo para este exemplar".

---

### RF-14 — Registar um dano num exemplar devolvido

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-14 |
| **User Story** | US14 — Como Bibliotecário quero registar um dano num exemplar devolvido, com fotografias, retirando-o de circulação, para ter prova do estado em que foi devolvido e não o voltar a emprestar. |
| **Ator** | Bibliotecário |
| **Descrição** | Durante a devolução, o bibliotecário regista o dano com descrição e fotografias; o exemplar sai de circulação. |
| **Pré-condições** | O bibliotecário está a registar a devolução do exemplar (RF-13). |
| **Pós-condições** | Existe um dano associado ao empréstimo, com 1 a 5 fotografias; o exemplar fica `Fora de circulação`. |
| **Origem** | Enunciado §2 ("o bibliotecário regista o dano com fotografias e o exemplar é retirado de circulação"); §5 (US14); CL-38 |

**Cenário principal**
1. Na devolução, o bibliotecário indica "Exemplar danificado".
2. O sistema pede a descrição e as fotografias.
3. O bibliotecário escreve a descrição e tira ou escolhe as fotografias.
4. O sistema comprime as fotografias e envia-as para o armazenamento privado de danos.
5. O sistema regista o dano e muda o exemplar para `Fora de circulação`.
6. O sistema conclui a devolução (RF-13, passo 4).

**Cenários secundários**
- **3.1** Nenhuma fotografia: o sistema não deixa avançar.
- **4.1** Falha no envio de uma fotografia: o sistema tenta de novo e, se continuar a falhar, permite repetir sem perder os dados escritos.

**Regras de negócio**
- **RN-14.1** Entre 1 e 5 fotografias por dano. **(proposta)**
- **RN-14.2** As fotografias são privadas: só os bibliotecários as veem.
- **RN-14.3** O dano não gera custo para o leitor. O modelo de dados já admite uma multa do tipo Dano (decisão D5), para o caso de o cliente a querer. **(proposta, CL-38)**
- **RN-14.4** Um empréstimo tem no máximo um registo de dano.

**Critérios de aceitação**
- **CA-14.1** Dada uma devolução com dano, descrição e 2 fotografias, quando o bibliotecário confirma, então o dano fica registado com 2 fotografias e o exemplar fica `Fora de circulação`.
- **CA-14.2** Dado um dano sem fotografias, quando o bibliotecário tenta confirmar, então o sistema mostra "Adicione pelo menos uma fotografia".
- **CA-14.3** Dadas 6 fotografias, quando o bibliotecário tenta adicionar a 6.ª, então o sistema não permite.
- **CA-14.4** Dado um leitor com sessão iniciada, quando tenta abrir o endereço de uma fotografia de dano, então o acesso é recusado.
- **CA-14.5** Dado um livro com uma reserva em espera, quando o seu exemplar é devolvido com dano, então o exemplar fica `Fora de circulação` (não `Guardado para reserva`) e a reserva continua `Em espera`.

---

### RF-15 — Consultar empréstimos ativos e histórico, e prolongar um empréstimo

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-15 |
| **User Story** | US15 — Como Leitor quero ver os meus empréstimos ativos e o meu histórico, e prolongar um empréstimo por mais 15 dias, desde que não esteja em atraso e não haja reservas para esse livro, para controlar os meus prazos e ter mais tempo para ler sem ir à biblioteca. |
| **Ator** | Leitor |
| **Descrição** | O leitor vê os seus empréstimos (ativos e passados) e pode pedir o prolongamento de um empréstimo ativo. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condições** | **Consulta:** nenhuma. **Prolongamento:** a data de devolução prevista aumenta 15 dias e o nº de prolongamentos aumenta 1. |
| **Origem** | Enunciado §5 (US15); CL-34, CL-74 |

**Cenário principal — consultar**
1. O leitor abre "Os meus empréstimos".
2. O sistema mostra os empréstimos ativos (título, capa, data de devolução, dias que faltam ou dias de atraso, multa estimada) e, noutro separador, o histórico.

**Cenário principal — prolongar**
1. Num empréstimo ativo, o leitor escolhe "Prolongar".
2. O sistema valida as condições (RN-15.1 a RN-15.3) no servidor.
3. O sistema soma 15 dias à data de devolução e mostra a nova data.

**Cenários secundários**
- **P2.1** O empréstimo está em atraso: o sistema recusa com "Empréstimo em atraso".
- **P2.2** Há reservas para o livro: o sistema recusa com "Há leitores à espera deste livro".
- **P2.3** O empréstimo já foi prolongado: o sistema recusa com "Já foi prolongado".
- **C2.1** O leitor não tem empréstimos: o sistema mostra um estado vazio com ligação ao catálogo.

**Regras de negócio**
- **RN-15.1** Só se prolonga um empréstimo `Emprestado` que não esteja em atraso.
- **RN-15.2** Não se prolonga se houver pelo menos uma reserva ativa para o livro (qualquer exemplar).
- **RN-15.3** Cada empréstimo pode ser prolongado 1 vez. **(proposta, CL-34)**
- **RN-15.4** Os 15 dias somam-se à data de devolução atual. **(proposta, CL-74)**
- **RN-15.5** Cada leitor só vê os seus próprios empréstimos (RGPD).
- **RN-15.6** A multa estimada de um empréstimo em atraso é calculada pelo servidor (RN-T.1), com o valor por dia do Regulamento. A app só a mostra.

**Critérios de aceitação**
- **CA-15.1** Dado um leitor com 2 empréstimos ativos e 5 antigos, quando abre "Os meus empréstimos", então vê 2 ativos e 5 no histórico.
- **CA-15.2** Dado um empréstimo com devolução a 10/03, sem atraso e sem reservas, quando o leitor prolonga a 05/03, então a nova data é 25/03.
- **CA-15.3** Dado um empréstimo em atraso, quando o leitor tenta prolongar, então o sistema recusa.
- **CA-15.4** Dado um livro com uma reserva ativa, quando o leitor tenta prolongar, então o sistema recusa.
- **CA-15.5** Dado um empréstimo já prolongado uma vez, quando o leitor tenta prolongar de novo, então o sistema recusa.
- **CA-15.6** Dado o leitor A, quando consulta a API com o identificador de um empréstimo do leitor B, então não obtém dados.
- **CA-15.7** Dado um empréstimo com 4 dias de atraso e multa de 0,50 €/dia no Regulamento, quando o leitor abre "Os meus empréstimos", então vê a multa estimada de 2,00 €, devolvida pelo servidor.

---

### RF-16 — Reservar um livro sem exemplares disponíveis

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-16 |
| **User Story** | US16 — Como Leitor quero reservar um livro sem exemplares disponíveis, entrando numa lista de espera, para o conseguir assim que for devolvido. |
| **Ator** | Leitor; Tempo (expiração) |
| **Descrição** | Quando todos os exemplares estão ocupados, o leitor entra numa lista de espera; quando um exemplar é devolvido, fica guardado para o 1.º da fila durante um prazo. |
| **Pré-condições** | O leitor tem sessão iniciada; o livro não tem exemplares que possam ser requisitados (RN-T.5). |
| **Pós-condições** | Existe uma reserva `Em espera` para o leitor, com a sua posição na fila. |
| **Origem** | Enunciado §2 ("Quando todos os exemplares de um livro estão emprestados, os leitores podem reservá-lo e entrar numa lista de espera"); §5 (US16, US27); CL-36, CL-37, CL-75 |

**Cenário principal**
1. No detalhe do livro sem exemplares disponíveis, o leitor escolhe "Reservar".
2. O sistema valida as condições (RN-16.1 a RN-16.3).
3. O sistema cria a reserva `Em espera` e mostra a posição na fila.
4. Quando um exemplar é devolvido (RF-13), o sistema muda a 1.ª reserva da fila para `Disponível para levantamento` e guarda o exemplar.
5. O leitor levanta o livro dentro do prazo; o bibliotecário confirma o levantamento (RF-29), a reserva fica `Concluída` e é criado o empréstimo.

**Cenários secundários**
- **2.1** O livro tem exemplares disponíveis: o sistema não permite reservar e oferece "Requisitar".
- **2.2** O leitor já tem uma reserva ou um empréstimo deste livro: o sistema recusa.
- **5.1** O leitor não levanta dentro do prazo: a reserva fica `Expirada` (RN-T.4) e o exemplar passa ao seguinte da fila, ou fica `Disponível`.
- **5.2** No levantamento, o leitor não cumpre as condições (RN-29.3): o levantamento é recusado e a reserva mantém-se disponível até ao fim do prazo.

**Regras de negócio**
- **RN-16.1** Só se reserva quando não há exemplares que possam ser requisitados (RN-T.5).
- **RN-16.2** Máximo de 3 reservas ativas por leitor. **(proposta, CL-36)**
- **RN-16.3** Não se reserva um livro que o leitor já tem requisitado, emprestado ou reservado.
- **RN-16.4** A fila é por ordem de chegada (data/hora da reserva).
- **RN-16.5** Prazo para levantar uma reserva disponível: 48 horas. **(proposta, CL-37)**
- **RN-16.6** Estados da reserva: `Em espera` → `Disponível para levantamento` → `Concluída` | `Expirada` | `Cancelada`.

**Critérios de aceitação**
- **CA-16.1** Dado um livro com todos os exemplares emprestados, quando o leitor reserva, então a reserva fica `Em espera` com a posição 1 (se for o primeiro).
- **CA-16.2** Dado um livro com 1 exemplar disponível, quando o leitor tenta reservar, então o sistema mostra "Requisitar" em vez de "Reservar".
- **CA-16.3** Dadas as reservas de A (1.º) e B (2.º), quando um exemplar é devolvido, então a reserva de A passa a `Disponível para levantamento` e a de B continua `Em espera` na posição 1.
- **CA-16.4** Dada uma reserva disponível há 48 horas sem levantamento, quando o prazo termina, então fica `Expirada` e a reserva seguinte passa a `Disponível para levantamento`.
- **CA-16.5** Dado um leitor com 3 reservas ativas, quando tenta reservar outro livro, então o sistema recusa.

---

### RF-17 — Consultar e cancelar reservas, vendo a posição na fila

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-17 |
| **User Story** | US17 — Como Leitor quero consultar e cancelar as minhas reservas, vendo a minha posição na fila, para saber quanto falta e libertar o lugar se já não quiser o livro. |
| **Ator** | Leitor |
| **Descrição** | O leitor vê as suas reservas ativas com a posição na fila (ou o prazo para levantar) e pode cancelá-las. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condições** | **Cancelar:** a reserva fica `Cancelada`; os leitores seguintes sobem uma posição; se a reserva estava disponível, o exemplar passa ao seguinte ou fica `Disponível`. |
| **Origem** | Enunciado §5 (US17) |

**Cenário principal**
1. O leitor abre "As minhas reservas".
2. O sistema mostra cada reserva com o livro, o estado e a posição na fila (ou o prazo para levantar, se estiver disponível).
3. O leitor escolhe "Cancelar" numa reserva e confirma.
4. O sistema cancela a reserva e atualiza a fila.

**Cenários secundários**
- **2.1** Sem reservas: o sistema mostra um estado vazio.
- **3.1** O leitor desiste na confirmação: nada muda.

**Regras de negócio**
- **RN-17.1** A posição é calculada (nº de reservas `Em espera` do mesmo livro criadas antes + 1).
- **RN-17.2** Cada leitor só vê e cancela as suas reservas.

**Critérios de aceitação**
- **CA-17.1** Dadas as reservas de A, B e C (por esta ordem), quando C abre "As minhas reservas", então vê a posição 3.
- **CA-17.2** Dadas as mesmas reservas, quando A cancela, então B passa à posição 1 e C à posição 2.
- **CA-17.3** Dada uma reserva `Disponível para levantamento`, quando o leitor a cancela, então o exemplar passa ao seguinte da fila ou fica `Disponível`.
- **CA-17.4** Dado o leitor B, quando tenta cancelar uma reserva do leitor A pela API, então o pedido é recusado.

---

### RF-29 — Confirmar o levantamento de um livro requisitado

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-29 |
| **User Story** | US-E3 — Como Bibliotecário quero confirmar o levantamento de um livro requisitado, para que o prazo de devolução comece a contar. |
| **Ator** | Bibliotecário |
| **Descrição** | Quando o leitor vai buscar o livro, o bibliotecário confirma o levantamento; começa a contar o prazo de devolução. |
| **Pré-condições** | Existe um empréstimo `Requisitado` (ou uma reserva `Disponível para levantamento`) do leitor, dentro do prazo. |
| **Pós-condições** | O empréstimo fica `Emprestado`, com data de levantamento e data de devolução (levantamento + 15 dias); o exemplar fica `Emprestado`; se for uma reserva, a reserva fica `Concluída`. |
| **Origem** | Enunciado §2; CL-31, CL-33 |

**Cenário principal**
1. O bibliotecário procura o leitor (RF-02/RF-03) ou lê o código do exemplar.
2. O sistema mostra as requisições e as reservas por levantar do leitor.
3. O bibliotecário confirma a entrega do exemplar.
4. Se for uma reserva, o sistema verifica no servidor as condições do leitor (RN-29.3) e cria o empréstimo; a reserva fica `Concluída`.
5. O sistema regista o levantamento e calcula a data de devolução.

**Cenários secundários**
- **2.1** A requisição ou a reserva expirou: não aparece (já foi cancelada ou expirada, RN-T.4).
- **3.1** O exemplar entregue não é o que está guardado para o leitor: o sistema avisa e não confirma.
- **4.1** O leitor não cumpre as condições: o sistema recusa e indica o motivo (ex.: "Tem multas por pagar"); a reserva mantém-se disponível até ao fim do prazo.

**Regras de negócio**
- **RN-29.1** A data de devolução = data de levantamento + prazo do Regulamento (15 dias). **(proposta, CL-31)**
- **RN-29.2** Requisições e reservas fora de prazo não podem ser levantadas (já foram canceladas ou expiradas, RN-T.4).
- **RN-29.3** No levantamento de uma reserva, o servidor verifica as mesmas condições da requisição (RN-12.1 a RN-12.4): sem livros em atraso, sem multas por pagar, menos de 3 livros requisitados ou emprestados e sem outro exemplar do mesmo livro. Numa requisição, estas condições já foram verificadas no RF-12.

**Critérios de aceitação**
- **CA-29.1** Dada uma requisição feita a 01/03, quando é levantada a 03/03, então a data de devolução é 18/03.
- **CA-29.2** Dada uma requisição cancelada por expiração, quando o bibliotecário a procura, então não aparece como pendente.
- **CA-29.3** Dada uma reserva `Disponível para levantamento` de um leitor sem atrasos nem multas, quando o bibliotecário confirma o levantamento, então a reserva fica `Concluída`, é criado um empréstimo `Emprestado` e o exemplar fica `Emprestado`.
- **CA-29.4** Dada uma reserva `Disponível para levantamento` de um leitor que entretanto ficou com uma multa por pagar, quando o bibliotecário tenta confirmar o levantamento, então o sistema recusa com "Tem multas por pagar" e a reserva continua disponível.

---

### RF-30 — Marcar uma multa como paga

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-30 |
| **User Story** | US-E4 — Como Bibliotecário quero marcar uma multa como paga, para que o leitor volte a poder requisitar. |
| **Ator** | Bibliotecário |
| **Descrição** | O bibliotecário regista que uma multa foi paga (o pagamento em si é feito por um componente de terceiros). |
| **Pré-condições** | Existe uma multa `Por pagar`. |
| **Pós-condições** | A multa fica `Paga`, com a data e o bibliotecário que a marcou. |
| **Origem** | Enunciado §2 (Fora do âmbito); CL-73 |

**Regras de negócio**
- **RN-30.1** Só bibliotecários marcam multas como pagas.
- **RN-30.2** Uma multa paga não volta a `Por pagar`.

**Critérios de aceitação**
- **CA-30.1** Dada uma multa `Por pagar`, quando o bibliotecário a marca como paga, então fica `Paga` e o leitor deixa de estar bloqueado por multas (RN-12.2).
- **CA-30.2** Dado um leitor, quando tenta marcar a sua multa como paga pela API, então o pedido é recusado.
