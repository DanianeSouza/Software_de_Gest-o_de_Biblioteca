# Requisitos funcionais — WP#5 — Notificações (bónus)

**Responsável:** Todos (a distribuir) · **Revisora:** Daniane Souza

> Só é implementado se o grupo decidir fazer o bónus (CARD 10). Regras marcadas com **(proposta)** dependem de uma clarificação ainda sem resposta do cliente.

**Contexto técnico:** as notificações são enviadas através do **Firebase Cloud Messaging (FCM)** (enunciado §3). Os envios são feitos no servidor (Edge Functions e tarefas agendadas), nunca pela app.

---

### RF-23 — Receber notificações com a app fechada e abrir o ecrã certo

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-23 |
| **User Story** | US23 — Como Leitor ou Bibliotecário quero receber notificações no meu telemóvel, mesmo com a app fechada, e ao tocar numa notificação abrir o ecrã a que ela se refere, para saber logo o que mudou sem ter de abrir a app. |
| **Ator** | Leitor, Bibliotecário; Serviço de notificações (FCM) |
| **Pré-condições** | O utilizador iniciou sessão no dispositivo e autorizou notificações. |
| **Pós-condições** | A notificação é mostrada e fica guardada na lista de notificações da app. |
| **Origem** | Enunciado §5 (US23); §3 (FCM); CL-61, CL-62 |

**Regras de negócio**
- **RN-23.1** O dispositivo regista o seu token FCM ao iniciar sessão e remove-o ao terminar sessão.
- **RN-23.2** Cada notificação leva o destino (ex.: detalhe do empréstimo X); ao tocar, a app abre esse ecrã.
- **RN-23.3** Todas as notificações ficam também numa lista dentro da app (útil na web e com notificações desligadas). **(proposta, CL-62)**

**Critérios de aceitação**
- **CA-23.1** Dada a app fechada, quando é enviada uma notificação ao leitor, então ela aparece no telemóvel.
- **CA-23.2** Dada uma notificação de empréstimo, quando o leitor toca nela, então a app abre o detalhe desse empréstimo.
- **CA-23.3** Dado um utilizador que terminou sessão, quando é enviada uma notificação para ele, então esse dispositivo não a recebe.

---

### RF-24 — Escolher que tipos de notificação recebo

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-24 |
| **User Story** | US24 — Como Leitor quero escolher que tipos de notificação recebo (empréstimos, lembretes, reservas), para só receber os avisos que me interessam. |
| **Ator** | Leitor |
| **Origem** | Enunciado §5 (US24) |

**Regras de negócio**
- **RN-24.1** Três tipos, ativos por defeito: Empréstimos (RF-25), Lembretes (RF-26), Reservas (RF-27).
- **RN-24.2** As preferências são respeitadas pelo servidor antes de enviar.

**Critérios de aceitação**
- **CA-24.1** Dado um leitor que desativou "Lembretes", quando falta 1 dia para a devolução, então não recebe o lembrete no telemóvel.
- **CA-24.2** Dado o mesmo leitor, quando é registado um empréstimo, então continua a receber a notificação de empréstimo.

---

### RF-25 — Notificar empréstimo e devolução

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-25 |
| **User Story** | US25 — Como Leitor quero ser notificado quando me é emprestado um livro, com a data de devolução, e quando a devolução é registada, com o resumo e a multa, se existir, para ter um comprovativo de cada movimento. |
| **Ator** | Sistema; Serviço de notificações (FCM) |
| **Origem** | Enunciado §2 e §5 (US25) |

**Critérios de aceitação**
- **CA-25.1** Dado um levantamento confirmado (RF-29), quando é registado, então o leitor recebe "Empréstimo de «título» — devolver até dd/mm".
- **CA-25.2** Dada uma devolução com 3 dias de atraso, quando é registada, então o leitor recebe o resumo com a multa de 1,50 € (com 0,50 €/dia).
- **CA-25.3** Dada uma devolução sem atraso, quando é registada, então a notificação não menciona multa.

---

### RF-26 — Lembrete antes da data de devolução e aviso de atraso

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-26 |
| **User Story** | US26 — Como Leitor quero ser lembrado um dia antes da data de devolução e avisado no primeiro dia de atraso, para não pagar multas por esquecimento. |
| **Ator** | Tempo; Serviço de notificações (FCM) |
| **Origem** | Enunciado §2 e §5 (US26); CL-60 |

**Regras de negócio**
- **RN-26.1** Uma tarefa agendada no servidor corre diariamente às 10h00. **(proposta, CL-60)**
- **RN-26.2** Lembrete: empréstimos com devolução amanhã. Aviso: empréstimos cuja data de devolução foi ontem e que continuam por devolver.
- **RN-26.3** Cada lembrete/aviso é enviado uma única vez por empréstimo.

**Critérios de aceitação**
- **CA-26.1** Dado um empréstimo com devolução a 15/03, quando a tarefa corre a 14/03, então o leitor recebe o lembrete.
- **CA-26.2** Dado o mesmo empréstimo por devolver, quando a tarefa corre a 16/03, então o leitor recebe o aviso de atraso.
- **CA-26.3** Dado que a tarefa corre duas vezes no mesmo dia, então o leitor recebe o lembrete só uma vez.

---

### RF-27 — Notificar alteração de disponibilidade de um livro reservado

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-27 |
| **User Story** | US27 — Como Leitor quero ser notificado quando a disponibilidade de um livro que reservei muda (quando fica disponível para levantamento e 12 horas antes de a reserva expirar), para não perder a minha vez. |
| **Ator** | Tempo; Serviço de notificações (FCM) |
| **Origem** | Enunciado §5 (US27); CL-37 |

**Regras de negócio**
- **RN-27.1** Quando a reserva passa a `Disponível para levantamento` (RF-16), o leitor é notificado de imediato.
- **RN-27.2** 12 horas antes do fim do prazo de levantamento (48 h → às 36 h), o leitor recebe um aviso. **(proposta, CL-37)**

**Critérios de aceitação**
- **CA-27.1** Dada uma reserva em 1.º lugar, quando um exemplar é devolvido, então o leitor recebe "«título» disponível para levantamento até dd/mm hh:mm".
- **CA-27.2** Dada uma reserva disponível às 10h00 de dia 1, quando são 22h00 de dia 2, então o leitor recebe o aviso de que a reserva expira em 12 horas.
- **CA-27.3** Dada uma reserva já levantada, quando chega a hora do aviso, então o aviso não é enviado.
