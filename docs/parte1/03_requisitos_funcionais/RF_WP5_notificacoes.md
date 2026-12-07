# Requisitos funcionais — WP#5 — Notificações (bónus)

**Responsável:** Todos (a distribuir) · **Revisora:** Daniane Souza

> Só é implementado se o grupo decidir fazer o bónus (CARD 10). Regras marcadas com **(proposta)** dependem de uma clarificação ainda sem resposta do cliente.

**Contexto técnico:** as notificações são enviadas através do **Firebase Cloud Messaging (FCM)** (enunciado §3). Os envios são feitos no servidor (Edge Functions e tarefas agendadas), nunca pela app.

**Plataformas:** as notificações no iPhone exigem uma conta Apple Developer paga. Como o grupo não a tem, o bónus é feito para **Android e web**. No iPhone, a app funciona na mesma e as notificações ficam na lista dentro da app (RN-23.3).

**Tarefas agendadas no servidor** (pg_cron, hora de Lisboa, RNF-R07):
- **diária, às 10h00:** lembretes e avisos de atraso (RF-26);
- **de hora a hora:** avisos de reserva perto de expirar (RF-27), na mesma tarefa que trata as expirações do WP#3 (RN-T.4).

**Numeração dos cenários secundários:** o número indica o passo do cenário principal onde acontece (ex.: 2.1 = alternativa ao passo 2).

---

### RF-23 — Receber notificações com a app fechada e abrir o ecrã certo

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-23 |
| **User Story** | US23 — Como Leitor ou Bibliotecário quero receber notificações no meu telemóvel, mesmo com a app fechada, e ao tocar numa notificação abrir o ecrã a que ela se refere, para saber logo o que mudou sem ter de abrir a app. |
| **Ator** | Leitor; Serviço de notificações (FCM) |
| **Descrição** | O sistema envia notificações para os dispositivos do leitor, mesmo com a app fechada; ao tocar, a app abre o ecrã a que a notificação se refere. |
| **Pré-condições** | O leitor iniciou sessão no dispositivo e autorizou notificações. |
| **Pós-condições** | A notificação é mostrada no dispositivo e fica também na lista de notificações da app (RN-23.3). |
| **Origem** | Enunciado §5 (US23); §3 (FCM); CL-61, CL-62 |

**Cenário principal**
1. Ao iniciar sessão, a app regista o token FCM do dispositivo no servidor.
2. Acontece um evento que gera notificação (RF-25, RF-26 ou RF-27).
3. O servidor guarda a notificação e envia-a pelo FCM para todos os dispositivos do leitor.
4. O dispositivo mostra a notificação, mesmo com a app fechada.
5. O leitor toca na notificação e a app abre o ecrã respetivo (ex.: detalhe do empréstimo).

**Cenários secundários**
- **1.1** O leitor recusou a permissão de notificações no telemóvel: a app continua a funcionar, as notificações ficam só na lista da app e as definições da app explicam como ativar.
- **3.1** O FCM responde que um token é inválido (ex.: sessão terminada sem rede, app desinstalada): o servidor apaga esse token e não volta a usá-lo.
- **3.2** O leitor tem a sessão iniciada em dois dispositivos: os dois recebem a notificação.
- **5.1** O ecrã de destino já não existe (ex.: reserva cancelada): a app abre a lista de notificações.

**Regras de negócio**
- **RN-23.1** O dispositivo regista o seu token FCM ao iniciar sessão e remove-o ao terminar sessão.
- **RN-23.2** Cada notificação leva o destino (ex.: detalhe do empréstimo X); ao tocar, a app abre esse ecrã.
- **RN-23.3** Todas as notificações ficam também numa lista dentro da app (útil na web, no iPhone e com notificações desligadas). **(proposta, CL-62)**
- **RN-23.4** Um utilizador pode ter vários dispositivos, cada um com o seu token. Os tokens que o FCM devolve como inválidos são apagados pelo servidor.
- **RN-23.5** Cada utilizador só lê as suas notificações e os seus tokens (RLS; RNF-F01, RNF-F03).
- **RN-23.6** O texto mostrado no telemóvel (incluindo o ecrã de bloqueio) não inclui o título do livro, porque o histórico de leituras é privado (RNF-F01). O título aparece só dentro da app. **(proposta)**
- **RN-23.7** Nesta versão, só o leitor recebe notificações. A US23 refere também o Bibliotecário, mas o enunciado não define nenhuma notificação para ele (as US24 a US27 são todas do leitor); fica como trabalho futuro. **(proposta)**

**Critérios de aceitação**
- **CA-23.1** Dada a app fechada num telemóvel Android, quando é enviada uma notificação ao leitor, então ela aparece no telemóvel.
- **CA-23.2** Dada uma notificação de empréstimo, quando o leitor toca nela, então a app abre o detalhe desse empréstimo.
- **CA-23.3** Dado um utilizador que terminou sessão, quando é enviada uma notificação para ele, então esse dispositivo não a recebe.
- **CA-23.4** Dado um leitor que recusou a permissão de notificações, quando é gerada uma notificação, então ela aparece na lista da app e a app não fecha nem mostra erros.
- **CA-23.5** Dado um token que o FCM devolve como inválido, quando o servidor tenta enviar, então o token é apagado e não é usado no envio seguinte.
- **CA-23.6** Dado um leitor com sessão em dois dispositivos, quando é enviada uma notificação, então os dois a recebem.
- **CA-23.7** Dado o leitor A, quando pede à API as notificações do leitor B, então não obtém dados.

---

### RF-24 — Escolher que tipos de notificação recebo

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-24 |
| **User Story** | US24 — Como Leitor quero escolher que tipos de notificação recebo (empréstimos, lembretes, reservas), para só receber os avisos que me interessam. |
| **Ator** | Leitor |
| **Descrição** | O leitor ativa ou desativa cada tipo de notificação; o servidor respeita a escolha antes de enviar. |
| **Pré-condições** | O leitor tem sessão iniciada. |
| **Pós-condições** | As preferências ficam guardadas no servidor e valem para todos os dispositivos do leitor. |
| **Origem** | Enunciado §5 (US24) |

**Cenário principal**
1. O leitor abre "Definições de notificações".
2. O sistema mostra os três tipos, cada um com o seu interruptor.
3. O leitor ativa ou desativa um tipo.
4. O sistema guarda a escolha no servidor.

**Cenários secundários**
- **3.1** O leitor desativa "Reservas": o sistema avisa que pode perder a vez se não souber que o livro está disponível e pede confirmação.
- **4.1** Sem ligação à internet: o sistema não altera a preferência e informa.

**Regras de negócio**
- **RN-24.1** Três tipos, ativos por defeito: Empréstimos (RF-25), Lembretes (RF-26), Reservas (RF-27).
- **RN-24.2** As preferências são respeitadas pelo servidor antes de enviar.
- **RN-24.3** Desativar um tipo só impede o envio para o telemóvel. As notificações desse tipo continuam a aparecer na lista dentro da app.

**Critérios de aceitação**
- **CA-24.1** Dado um leitor que desativou "Lembretes", quando falta 1 dia para a devolução, então não recebe o lembrete no telemóvel, mas o lembrete aparece na lista da app.
- **CA-24.2** Dado o mesmo leitor, quando é registado um empréstimo, então continua a receber a notificação de empréstimo.
- **CA-24.3** Dado um leitor que tenta desativar "Reservas", quando toca no interruptor, então o sistema mostra o aviso e só desativa se ele confirmar.

---

### RF-25 — Notificar empréstimo e devolução

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-25 |
| **User Story** | US25 — Como Leitor quero ser notificado quando me é emprestado um livro, com a data de devolução, e quando a devolução é registada, com o resumo e a multa, se existir, para ter um comprovativo de cada movimento. |
| **Ator** | Sistema; Serviço de notificações (FCM) |
| **Descrição** | Quando o bibliotecário confirma um levantamento (RF-29) ou uma devolução (RF-13), o servidor envia ao leitor uma notificação com os dados desse movimento. |
| **Pré-condições** | O leitor tem o tipo "Empréstimos" ativo (RF-24). |
| **Pós-condições** | O leitor recebe a notificação; a notificação fica na lista da app. |
| **Origem** | Enunciado §2 e §5 (US25) |

**Cenário principal**
1. O bibliotecário confirma um levantamento ou uma devolução.
2. Na mesma operação do servidor, é criada a notificação com o destino (detalhe do empréstimo).
3. O servidor envia a notificação (RF-23).

**Cenários secundários**
- **3.1** O envio pelo FCM falha: a notificação fica na lista da app e o envio é tentado de novo uma vez.

**Regras de negócio**
- **RN-25.1** A notificação é criada pelo servidor, a partir dos dados gravados (data de devolução, dias de atraso, valor da multa), e nunca pela app.
- **RN-25.2** Uma falha no envio da notificação não anula o levantamento nem a devolução.
- **RN-25.3** Cada movimento gera uma só notificação.

**Critérios de aceitação**
- **CA-25.1** Dado um levantamento confirmado (RF-29), quando é registado, então o leitor recebe "Novo empréstimo — devolver até dd/mm" e, ao abrir, vê o título do livro.
- **CA-25.2** Dada uma devolução com 3 dias de atraso, quando é registada, então o leitor recebe o resumo com a multa de 1,50 € (com 0,50 €/dia).
- **CA-25.3** Dada uma devolução sem atraso, quando é registada, então a notificação não menciona multa.
- **CA-25.4** Dado que o FCM está indisponível, quando o bibliotecário confirma uma devolução, então a devolução fica registada e a notificação aparece na lista da app.

---

### RF-26 — Lembrete antes da data de devolução e aviso de atraso

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-26 |
| **User Story** | US26 — Como Leitor quero ser lembrado um dia antes da data de devolução e avisado no primeiro dia de atraso, para não pagar multas por esquecimento. |
| **Ator** | Tempo; Serviço de notificações (FCM) |
| **Descrição** | Uma tarefa diária no servidor envia um lembrete na véspera da data de devolução e um aviso no 1.º dia de atraso. |
| **Pré-condições** | O leitor tem o tipo "Lembretes" ativo (RF-24). |
| **Pós-condições** | Cada lembrete e cada aviso é enviado uma vez por empréstimo e por data de devolução. |
| **Origem** | Enunciado §2 e §5 (US26); CL-60 |

**Cenário principal**
1. Às 10h00 (hora de Lisboa), a tarefa diária procura os empréstimos `Emprestado` com devolução amanhã e os que tinham devolução ontem e continuam por devolver.
2. Para cada um ainda não avisado para essa data de devolução, o servidor cria e envia o lembrete ou o aviso (RF-23).
3. O servidor regista que o aviso foi enviado.

**Cenários secundários**
- **1.1** O empréstimo foi prolongado (RF-15): a data de devolução mudou e há um novo lembrete para a nova data.
- **1.2** O livro foi devolvido antes da hora da tarefa: não é enviado nada.

**Regras de negócio**
- **RN-26.1** A tarefa corre diariamente às 10h00, hora de Lisboa, também nos dias de mudança de hora (RNF-R07). **(proposta, CL-60)**
- **RN-26.2** Lembrete: empréstimos com devolução amanhã. Aviso: empréstimos cuja data de devolução foi ontem e que continuam por devolver.
- **RN-26.3** Cada lembrete e cada aviso é enviado uma vez por empréstimo e por data de devolução: depois de um prolongamento, o leitor recebe o lembrete da nova data.

**Critérios de aceitação**
- **CA-26.1** Dado um empréstimo com devolução a 15/03, quando a tarefa corre a 14/03, então o leitor recebe o lembrete.
- **CA-26.2** Dado o mesmo empréstimo por devolver, quando a tarefa corre a 16/03, então o leitor recebe o aviso de atraso.
- **CA-26.3** Dado que a tarefa corre duas vezes no mesmo dia, então o leitor recebe o lembrete só uma vez.
- **CA-26.4** Dado um empréstimo com devolução a 15/03, já lembrado a 14/03 e prolongado para 30/03, quando a tarefa corre a 29/03, então o leitor recebe um novo lembrete.
- **CA-26.5** Dado o dia da mudança para a hora de verão, quando a tarefa corre, então corre às 10h00 da hora de Lisboa (e não às 10h00 UTC).

---

### RF-27 — Notificar alteração de disponibilidade de um livro reservado

| Campo | Conteúdo |
|---|---|
| **Identificador** | RF-27 |
| **User Story** | US27 — Como Leitor quero ser notificado quando a disponibilidade de um livro que reservei muda (quando fica disponível para levantamento e 12 horas antes de a reserva expirar), para não perder a minha vez. |
| **Ator** | Tempo; Serviço de notificações (FCM) |
| **Descrição** | O leitor é avisado quando a sua reserva fica disponível para levantamento e quando faltam 12 horas para expirar. |
| **Pré-condições** | O leitor tem o tipo "Reservas" ativo (RF-24) e uma reserva ativa. |
| **Pós-condições** | O leitor sabe que pode levantar o livro e até quando. |
| **Origem** | Enunciado §5 (US27); CL-37 |

**Cenário principal**
1. Uma reserva do leitor passa a `Disponível para levantamento`: por uma devolução, pela expiração ou cancelamento da reserva anterior (WP#3) ou por um exemplar voltar a circulação (WP#2).
2. O servidor envia de imediato a notificação, com a hora limite de levantamento.
3. De hora a hora, a tarefa agendada procura as reservas disponíveis cujo prazo termina nas próximas 12 horas e que ainda não foram avisadas.
4. O servidor envia o aviso de que a reserva vai expirar.

**Cenários secundários**
- **3.1** O livro já foi levantado ou a reserva foi cancelada: o aviso não é enviado.

**Regras de negócio**
- **RN-27.1** Quando a reserva passa a `Disponível para levantamento` (RF-16), o leitor é notificado de imediato.
- **RN-27.2** O aviso é enviado quando faltam 12 horas para o fim do prazo de levantamento (fim do prazo − 12 h). O prazo é lido do Regulamento (RNF-S05); com o prazo atual de 48 h, o aviso sai 36 h depois de a reserva ficar disponível. Como a tarefa corre de hora a hora, o aviso pode sair até 1 hora depois. **(proposta, CL-37)**
- **RN-27.3** O leitor é também avisado quando uma requisição ou uma reserva expira por não ter sido levantada (RN-T.4 do WP#3). **(proposta)**

**Critérios de aceitação**
- **CA-27.1** Dada uma reserva em 1.º lugar, quando um exemplar é devolvido, então o leitor recebe "Reserva disponível para levantamento até dd/mm hh:mm" e, ao abrir, vê o título do livro.
- **CA-27.2** Dada uma reserva disponível às 10h00 de dia 1, com prazo de 48 h, quando a tarefa corre às 22h00 de dia 2, então o leitor recebe o aviso de que a reserva expira em 12 horas.
- **CA-27.3** Dada uma reserva já levantada, quando chega a hora do aviso, então o aviso não é enviado.
- **CA-27.4** Dado o prazo de levantamento alterado no Regulamento para 72 h, quando uma reserva fica disponível às 10h00 de dia 1, então o aviso sai às 22h00 de dia 3.
- **CA-27.5** Dada uma reserva não levantada no prazo, quando expira, então o leitor recebe "A sua reserva expirou".
