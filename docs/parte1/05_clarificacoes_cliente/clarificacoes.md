# Clarificações com o cliente

> *"O enunciado contém regras de negócio explícitas e implícitas, e deixa propositadamente pontos em aberto. Não assumam nada: perguntem ao cliente e registem as respostas."* (Enunciado, secção 4.2)

Este documento regista todas as perguntas feitas ao cliente (o docente) e as respostas obtidas. Os requisitos funcionais e não funcionais citam estas clarificações pelo seu ID (`CL-xx`) como origem.

**Como usar:**
1. Quem tem uma dúvida acrescenta uma linha com o estado `❓ Por perguntar`.
2. A Team Leader junta as perguntas e envia-as ao cliente.
3. Quando chega a resposta, regista-se a resposta, a data e o estado `✅ Respondida`.
4. **Uma pergunta respondida nunca se apaga.** Se a resposta mudar, acrescenta-se uma nova linha que refere a anterior.

**Estados:** ❓ Por perguntar · 📨 Enviada · ✅ Respondida · 🔵 Decisão do grupo (não perguntada ou sem resposta)

📌 Para cada pergunta, as opções possíveis e a proposta do grupo estão em [analise_regras_em_falta.md](analise_regras_em_falta.md). Ao perguntar, apresentem a **proposta** e peçam ao cliente para a validar.

> **11/12/2026:** o cliente respondeu às perguntas enviadas a 09/12. As decisões mais importantes: **não há levantamento** (o empréstimo começa no pedido na app e a reserva passa a empréstimo automaticamente), multa de **0,15 €/dia sem máximo**, um livro pode ter **vários géneros** e só há **multa por atraso**.

---

## Geral

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-00 | A secção 4.2 do enunciado tem a lista de "exemplos de perguntas" vazia. Falta conteúdo? | Não perguntada: a lista vazia da secção 4.2 era para estas perguntas. | — | 🔵 |
| CL-01 | O leitor regista-se sozinho na app, ou é o bibliotecário que cria a conta? | O leitor cria a conta diretamente na app. | 11/12/2026 | ✅ |
| CL-02 | Como é gerado o número de leitor (sequencial, formato próprio)? | Não perguntada: decisão do grupo (número sequencial atribuído automaticamente). | — | 🔵 |
| CL-03 | Que funcionalidades têm de funcionar sem rede (offline)? Basta consultar o que já foi carregado? | Concorda: sem rede, consulta-se o que já foi carregado, sem alterar. | 11/12/2026 | ✅ |
| CL-04 | Há requisitos de acessibilidade obrigatórios (tamanho mínimo de letra, contraste, leitor de ecrã)? | Não perguntada: decisão do grupo (RNF-U01 a U05). | — | 🔵 |
| CL-05 | A app tem de estar disponível noutros idiomas além do português? | Não perguntada: decisão do grupo (só português de Portugal). | — | 🔵 |
| CL-06 | Existe mais do que um tipo de bibliotecário (ex.: administrador que gere bibliotecários)? | Não. Há só um tipo de bibliotecário. | 11/12/2026 | ✅ |

## WP#1 — Leitores

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-10 | Que dados pessoais do leitor são obrigatórios (nome, email, telemóvel, morada, data de nascimento, NIF...)? | Concorda: nome, email, telemóvel e data de nascimento obrigatórios. | 11/12/2026 | ✅ |
| CL-11 | Os "interesses" do leitor são os géneros literários, ou podem ser também autores? | Concorda: os interesses são géneros. | 11/12/2026 | ✅ |
| CL-12 | Como devem ser geradas as sugestões? Só pelos géneros de interesse? Excluir livros já lidos? Quantas sugestões? | Concorda: livros desses géneros ainda não lidos, os mais bem avaliados (até 10). | 11/12/2026 | ✅ |
| CL-13 | Pode eliminar a conta um leitor com empréstimos ativos, reservas ou multas por pagar? | Pelo RGPD a conta tem de poder ser eliminada, mas enquanto o leitor tiver multas por pagar ou livros por devolver não a pode eliminar. | 11/12/2026 | ✅ |
| CL-14 | Ao eliminar a conta, o histórico de empréstimos e as avaliações são apagados ou anonimizados? | Não é razoável os dados deixarem de existir: o histórico e as avaliações ficam (anónimos); os dados pessoais e a fotografia são apagados. | 11/12/2026 | ✅ |
| CL-15 | A fotografia do leitor é obrigatória? | Concorda: a fotografia é opcional. | 11/12/2026 | ✅ |

## WP#2 — Livros e exemplares

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-20 | São aceites ISBN-10 e ISBN-13? Um ISBN-10 deve ser convertido para ISBN-13? | Decisão do grupo, aprovada: aceitam-se ISBN-10 e ISBN-13; guarda-se em ISBN-13. | 11/12/2026 | ✅ |
| CL-21 | Quando as fontes discordam, qual tem prioridade em cada campo (capa, descrição, autores, título)? | Consultam-se as duas fontes e é o bibliotecário que escolhe, em cada campo, o valor que fica. | 11/12/2026 | ✅ |
| CL-22 | Como deve aparecer "de onde veio cada dado" (etiqueta por campo, ou escolha entre as opções de cada fonte)? | Fica ao critério do grupo, da forma mais intuitiva possível. | 11/12/2026 | ✅ |
| CL-23 | Se nenhuma fonte conhecer o ISBN, o bibliotecário preenche tudo à mão? | Concorda: o bibliotecário preenche à mão. | 11/12/2026 | ✅ |
| CL-24 | Um livro pode ter mais do que um género? | Sim, um livro pode ter mais do que um género. | 11/12/2026 | ✅ |
| CL-25 | Que estados de conservação existem (ex.: Novo, Bom, Razoável, Mau)? | Um exemplar em mau estado pode ser emprestado. | 11/12/2026 | ✅ |
| CL-26 | Como é o código do exemplar (gerado pela app ou escrito pelo bibliotecário)? | O código é gerado automaticamente. | 11/12/2026 | ✅ |
| CL-27 | Um exemplar retirado de circulação pode voltar a circular (ex.: depois de reparado)? | Sim, voltando a ser posto em circulação. | 11/12/2026 | ✅ |
| CL-28 | Pode apagar-se um livro que já teve empréstimos? | Não deve ser possível registar um ISBN inválido, mas deve ser possível corrigir o ISBN de um livro. | 11/12/2026 | ✅ |

## WP#3 — Empréstimos e reservas

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-30 | Qual é o valor da multa por dia de atraso? Existe um valor máximo? | 0,15 € por dia de atraso, acumulável, sem valor máximo. | 11/12/2026 | ✅ |
| CL-31 | Os 15 dias contam a partir da requisição na app ou do levantamento na biblioteca? | Contam a partir do pedido na app. | 11/12/2026 | ✅ |
| CL-32 | Quanto tempo tem o leitor para levantar um livro requisitado? O que acontece se não o levantar? | Não há levantamento: assume-se que o leitor levantou o livro. O prazo conta desde o pedido na app, mesmo que não o vá buscar. | 11/12/2026 | ✅ |
| CL-33 | Quem regista o levantamento e a devolução: o leitor na app ou o bibliotecário ao balcão? | A devolução é registada pelo bibliotecário. Não há registo de levantamento. | 11/12/2026 | ✅ |
| CL-34 | Quantas vezes se pode prolongar o mesmo empréstimo? | No máximo 1 vez, sem atraso e antes da data de devolução; o empréstimo fica com 30 dias no total. | 11/12/2026 | ✅ |
| CL-35 | O limite de "máximo 3 livros" conta só os empréstimos ativos, ou também as requisições por levantar e as reservas? | O leitor pode ter, no máximo, 3 empréstimos e 3 reservas (os limites são separados). | 11/12/2026 | ✅ |
| CL-36 | Há um limite de reservas por leitor? | Máximo de 3 reservas. | 11/12/2026 | ✅ |
| CL-37 | Quando um exemplar fica livre e há lista de espera, quanto tempo fica guardado para o 1º da fila? | Não há levantamento: quando um exemplar fica disponível, passa automaticamente para o 1.º da lista de espera (o empréstimo começa nesse momento). | 11/12/2026 | ✅ |
| CL-38 | Um exemplar danificado gera multa ou custo para o leitor? | Na app só existe multa por atraso. O código deve permitir acrescentar outros tipos de multa no futuro. | 11/12/2026 | ✅ |
| CL-39 | Os dias de atraso contam fins de semana e feriados (ou dias em que a biblioteca está fechada)? | Sim, contam todos os dias, incluindo fins de semana e dias em que a biblioteca está fechada. | 11/12/2026 | ✅ |
| CL-40 | Um leitor pode requisitar um livro que já tem requisitado (outro exemplar)? | Concorda: não pode ter dois exemplares do mesmo livro. | 11/12/2026 | ✅ |

## WP#4 — Avaliações

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-50 | Um leitor pode avaliar o mesmo livro uma vez, ou uma vez por cada empréstimo? | Pode reavaliar quando quiser; a condição é ter feito o empréstimo do livro. | 11/12/2026 | ✅ |
| CL-51 | Pode avaliar-se mais tarde, ou só no momento da devolução? | Pode avaliar a partir do momento em que o livro é emprestado (considera-se que foi lido). | 11/12/2026 | ✅ |
| CL-52 | Os comentários ofensivos são filtrados automaticamente antes de publicar, ou só tratados depois de denunciados? | Não há filtro automático: os comentários só são tratados depois, pelo bibliotecário. | 11/12/2026 | ✅ |
| CL-53 | O que pode o bibliotecário fazer a um comentário denunciado (ocultar, apagar, avisar ou bloquear o leitor)? | É o bibliotecário que decide o que fazer ao comentário denunciado. | 11/12/2026 | ✅ |
| CL-54 | Com quantas denúncias um comentário fica oculto até ser revisto? | Respondida com a CL-52: não há ocultação automática; o bibliotecário decide. | — | 🔵 |
| CL-55 | O leitor pode retirar o "útil"? Pode marcar a própria avaliação como útil? | Sem resposta: decisão do grupo (pode retirar a marcação; não pode marcar a própria avaliação). | — | 🔵 |
| CL-56 | No Top 5, há um número mínimo de avaliações para um livro entrar? Que períodos existem (mês, ano, personalizado)? | O Top 5 mostra os livros com mais avaliações e notas mais altas. | 11/12/2026 | ✅ |
| CL-57 | O "período" do Top 5 refere-se à data das avaliações ou à data dos empréstimos? | Respondida com a CL-56: decisão do grupo (o período conta pela data das avaliações). | — | 🔵 |

## Perguntas novas (vindas da análise de regras em falta)

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-70 | Concordam com estes estados de circulação do exemplar: Disponível, Requisitado, Emprestado, Guardado para reserva e Fora de circulação? (separados do estado de conservação) | Concorda com estados de circulação e de conservação separados (sem os estados de levantamento, que deixam de existir). | 11/12/2026 | ✅ |
| CL-71 | "No máximo 3 livros requisitados": com 3 livros, o leitor ainda pode pedir um 4º? | O limite é 3: nunca se pode ter mais. | 11/12/2026 | ✅ |
| CL-72 | Um livro em atraso ainda não devolvido já tem multa, ou a multa só nasce na devolução? | A multa já fica registada mesmo antes da devolução e vai aumentando todos os dias de atraso. | 11/12/2026 | ✅ |
| CL-73 | O bibliotecário pode perdoar ou anular uma multa? | Não: a multa é aplicada e o bibliotecário só a marca como paga ou não paga. | 11/12/2026 | ✅ |
| CL-74 | O prolongamento soma 15 dias à data de devolução atual, ou conta a partir do dia do pedido? | O empréstimo fica com 30 dias no total (15 + 15). | 11/12/2026 | ✅ |
| CL-75 | Um leitor bloqueado (com atraso ou multa) pode fazer reservas? | Não: um leitor com multas não pode fazer reservas; tem de as pagar primeiro. | 11/12/2026 | ✅ |
| CL-76 | Como se trata um livro perdido (nunca devolvido)? O leitor paga? | Não se considera o caso de um livro perdido. | 11/12/2026 | ✅ |
| CL-77 | Há leitores menores de idade? Os menores de 13 anos precisam do consentimento do encarregado de educação (RGPD, Lei 58/2019 art. 16.º)? | Sim, são permitidos, sem verificação de idade. | 11/12/2026 | ✅ |
| CL-78 | Um bibliotecário pode também ser leitor com a mesma conta? | Concorda: precisa de uma conta de leitor separada. | 11/12/2026 | ✅ |
| CL-79 | Faltar ao levantamento de uma requisição tem penalização? | Não existe levantamento: assume-se sempre que o leitor levantou o livro. | 11/12/2026 | ✅ |
| CL-81 | O modelo de domínio deve seguir o formato DDD (aggregates) ou o modelo conceptual UML? | Modelo **conceptual** de domínio em UML: 1.º classes, 2.º atributos, 3.º relações, 4.º multiplicidades. Notação: `- atributo`, `[0..1]` opcional, `[1..9]` multivalor, `/calculado` derivado, `«enumeration»` ligada por seta a tracejado (exemplo: TipoPagamento — MBWay, Transferência, Numerário). | 24/11/2026 | ✅ |
| CL-80 | A app Flutter deve correr também na web para os computadores (o "backoffice web")? | Não: a web já não será lecionada; a app tem de funcionar em mobile (telemóveis e tablets). | 25/12/2026 | ✅ |
| CL-82 | É obrigatório aplicar o offline-first do documento M5 (ler e escrever sempre localmente e sincronizar depois)? | Não é obrigatório. | 25/12/2026 | ✅ |
| CL-83 | Sem rede, é preciso guardar as alterações para as enviar mais tarde (fila de alterações)? | Não. Basta guardar cópias locais da informação relevante; escritas locais com sincronização posterior não são obrigatórias. A CL-03 mantém-se. | 25/12/2026 | ✅ |
| CL-84 | A versão para computador pode ser Windows em vez de web (o sqflite não funciona na web)? | Não é preciso: o funcionamento em Windows, Mac ou Linux não é avaliado. | 25/12/2026 | ✅ |
| CL-85 | É para usar o Supabase Realtime? | Sim, em uma ou duas tabelas, para demonstrar que foi implementado. | 25/12/2026 | ✅ |

## WP#5 — Notificações (bónus)

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-60 | A que horas devem ser enviados os lembretes e avisos? | Não perguntada: decisão do grupo (10h00, hora de Portugal). | — | 🔵 |
| CL-61 | Que notificações recebe o bibliotecário? | Não perguntada: decisão do grupo (nesta versão, o bibliotecário não recebe notificações). | — | 🔵 |
| CL-62 | Notificações também na versão web (computador)? | Deixa de se aplicar: só a versão mobile é avaliada (CL-80). | 25/12/2026 | ✅ |
