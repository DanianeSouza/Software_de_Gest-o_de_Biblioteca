# Clarificações com o cliente

> *"O enunciado contém regras de negócio explícitas e implícitas, e deixa propositadamente pontos em aberto. Não assumam nada: perguntem ao cliente e registem as respostas."* (Enunciado, secção 4.2)

Este documento regista todas as perguntas feitas ao cliente (o docente) e as respostas obtidas. Os requisitos funcionais e não funcionais citam estas clarificações pelo seu ID (`CL-xx`) como origem.

**Como usar:**
1. Quem tem uma dúvida acrescenta uma linha com o estado `❓ Por perguntar`.
2. A Team Leader junta as perguntas e envia-as ao cliente.
3. Quando chega a resposta, regista-se a resposta, a data e o estado `✅ Respondida`.
4. **Uma pergunta respondida nunca se apaga.** Se a resposta mudar, acrescenta-se uma nova linha que refere a anterior.

**Estados:** ❓ Por perguntar · 📨 Enviada · ✅ Respondida

📌 Para cada pergunta, as opções possíveis e a proposta do grupo estão em [analise_regras_em_falta.md](analise_regras_em_falta.md). Ao perguntar, apresentem a **proposta** e peçam ao cliente para a validar.

> ⚠️ No enunciado, a lista "Exemplos de perguntas que se espera que surjam" (secção 4.2) está vazia. Pergunta CL-00: confirmar com o docente se falta conteúdo.

---

## Geral

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-00 | A secção 4.2 do enunciado tem a lista de "exemplos de perguntas" vazia. Falta conteúdo? | | | ❓ |
| CL-01 | O leitor regista-se sozinho na app, ou é o bibliotecário que cria a conta? | | | ❓ |
| CL-02 | Como é gerado o número de leitor (sequencial, formato próprio)? | | | ❓ |
| CL-03 | Que funcionalidades têm de funcionar sem rede (offline)? Basta consultar o que já foi carregado? | | | ❓ |
| CL-04 | Há requisitos de acessibilidade obrigatórios (tamanho mínimo de letra, contraste, leitor de ecrã)? | | | ❓ |
| CL-05 | A app tem de estar disponível noutros idiomas além do português? | | | ❓ |
| CL-06 | Existe mais do que um tipo de bibliotecário (ex.: administrador que gere bibliotecários)? | | | ❓ |

## WP#1 — Leitores

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-10 | Que dados pessoais do leitor são obrigatórios (nome, email, telemóvel, morada, data de nascimento, NIF...)? | | | ❓ |
| CL-11 | Os "interesses" do leitor são os géneros literários, ou podem ser também autores? | | | ❓ |
| CL-12 | Como devem ser geradas as sugestões? Só pelos géneros de interesse? Excluir livros já lidos? Quantas sugestões? | | | ❓ |
| CL-13 | Pode eliminar a conta um leitor com empréstimos ativos, reservas ou multas por pagar? | | | ❓ |
| CL-14 | Ao eliminar a conta, o histórico de empréstimos e as avaliações são apagados ou anonimizados? | | | ❓ |
| CL-15 | A fotografia do leitor é obrigatória? | | | ❓ |

## WP#2 — Livros e exemplares

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-20 | São aceites ISBN-10 e ISBN-13? Um ISBN-10 deve ser convertido para ISBN-13? | | | ❓ |
| CL-21 | Quando as fontes discordam, qual tem prioridade em cada campo (capa, descrição, autores, título)? | | | ❓ |
| CL-22 | Como deve aparecer "de onde veio cada dado" (etiqueta por campo, ou escolha entre as opções de cada fonte)? | | | ❓ |
| CL-23 | Se nenhuma fonte conhecer o ISBN, o bibliotecário preenche tudo à mão? | | | ❓ |
| CL-24 | Um livro pode ter mais do que um género? | | | ❓ |
| CL-25 | Que estados de conservação existem (ex.: Novo, Bom, Razoável, Mau)? | | | ❓ |
| CL-26 | Como é o código do exemplar (gerado pela app ou escrito pelo bibliotecário)? | | | ❓ |
| CL-27 | Um exemplar retirado de circulação pode voltar a circular (ex.: depois de reparado)? | | | ❓ |
| CL-28 | Pode apagar-se um livro que já teve empréstimos? | | | ❓ |

## WP#3 — Empréstimos e reservas

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-30 | Qual é o valor da multa por dia de atraso? Existe um valor máximo? | | | ❓ |
| CL-31 | Os 15 dias contam a partir da requisição na app ou do levantamento na biblioteca? | | | ❓ |
| CL-32 | Quanto tempo tem o leitor para levantar um livro requisitado? O que acontece se não o levantar? | | | ❓ |
| CL-33 | Quem regista o levantamento e a devolução: o leitor na app ou o bibliotecário ao balcão? | | | ❓ |
| CL-34 | Quantas vezes se pode prolongar o mesmo empréstimo? | | | ❓ |
| CL-35 | O limite de "máximo 3 livros" conta só os empréstimos ativos, ou também as requisições por levantar e as reservas? | | | ❓ |
| CL-36 | Há um limite de reservas por leitor? | | | ❓ |
| CL-37 | Quando um exemplar fica livre e há lista de espera, quanto tempo fica guardado para o 1º da fila? | | | ❓ |
| CL-38 | Um exemplar danificado gera multa ou custo para o leitor? | | | ❓ |
| CL-39 | Os dias de atraso contam fins de semana e feriados (ou dias em que a biblioteca está fechada)? | | | ❓ |
| CL-40 | Um leitor pode requisitar um livro que já tem requisitado (outro exemplar)? | | | ❓ |

## WP#4 — Avaliações

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-50 | Um leitor pode avaliar o mesmo livro uma vez, ou uma vez por cada empréstimo? | | | ❓ |
| CL-51 | Pode avaliar-se mais tarde, ou só no momento da devolução? | | | ❓ |
| CL-52 | Os comentários ofensivos são filtrados automaticamente antes de publicar, ou só tratados depois de denunciados? | | | ❓ |
| CL-53 | O que pode o bibliotecário fazer a um comentário denunciado (ocultar, apagar, avisar ou bloquear o leitor)? | | | ❓ |
| CL-54 | Com quantas denúncias um comentário fica oculto até ser revisto? | | | ❓ |
| CL-55 | O leitor pode retirar o "útil"? Pode marcar a própria avaliação como útil? | | | ❓ |
| CL-56 | No Top 5, há um número mínimo de avaliações para um livro entrar? Que períodos existem (mês, ano, personalizado)? | | | ❓ |
| CL-57 | O "período" do Top 5 refere-se à data das avaliações ou à data dos empréstimos? | | | ❓ |

## Perguntas novas (vindas da análise de regras em falta)

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-70 | Concordam com estes estados de circulação do exemplar: Disponível, Requisitado, Emprestado, Guardado para reserva e Fora de circulação? (separados do estado de conservação) | | | ❓ |
| CL-71 | "No máximo 3 livros requisitados": com 3 livros, o leitor ainda pode pedir um 4º? | | | ❓ |
| CL-72 | Um livro em atraso ainda não devolvido já tem multa, ou a multa só nasce na devolução? | | | ❓ |
| CL-73 | O bibliotecário pode perdoar ou anular uma multa? | | | ❓ |
| CL-74 | O prolongamento soma 15 dias à data de devolução atual, ou conta a partir do dia do pedido? | | | ❓ |
| CL-75 | Um leitor bloqueado (com atraso ou multa) pode fazer reservas? | | | ❓ |
| CL-76 | Como se trata um livro perdido (nunca devolvido)? O leitor paga? | | | ❓ |
| CL-77 | Há leitores menores de idade? Os menores de 13 anos precisam do consentimento do encarregado de educação (RGPD, Lei 58/2019 art. 16.º)? | | | ❓ |
| CL-78 | Um bibliotecário pode também ser leitor com a mesma conta? | | | ❓ |
| CL-79 | Faltar ao levantamento de uma requisição tem penalização? | | | ❓ |
| CL-81 | O modelo de domínio deve seguir o formato DDD (aggregates) ou o modelo conceptual UML? | Modelo **conceptual** de domínio em UML: 1.º classes, 2.º atributos, 3.º relações, 4.º multiplicidades. Notação: `- atributo`, `[0..1]` opcional, `[1..9]` multivalor, `/calculado` derivado, `«enumeration»` ligada por seta a tracejado (exemplo: TipoPagamento — MBWay, Transferência, Numerário). | 24/11/2026 | ✅ |
| CL-80 | A app Flutter deve correr também na web para os computadores (o "backoffice web")? | | | ❓ |

## WP#5 — Notificações (bónus)

| ID | Pergunta | Resposta do cliente | Data | Estado |
|---|---|---|---|---|
| CL-60 | A que horas devem ser enviados os lembretes e avisos? | | | ❓ |
| CL-61 | Que notificações recebe o bibliotecário? | | | ❓ |
| CL-62 | Notificações também na versão web (computador)? | | | ❓ |
