# Diagrama de casos de uso

**Responsável:** Daniel Souza (Design) · **Revisor:** Diogo Santos

Diagrama UML com todos os atores e as relações associadas (associação, generalização, `«include»`, `«extend»`) (Enunciado, secção 4.1), seguindo os slides *Requisitos e Modelação* do docente.

## Atores

| Ator | Tipo | Descrição |
|---|---|---|
| Leitor | Principal | Utilizador registado que pesquisa, requisita, reserva e avalia livros |
| Bibliotecário | Principal | Gere livros, exemplares, leitores, devoluções, danos e moderação |
| Catálogos bibliográficos | Secundário (sistema externo) | Google Books, Open Library e fontes futuras |
| Tempo | Secundário | Despoleta lembretes, avisos de atraso e expiração de reservas |
| Serviço de notificações (FCM) | Secundário (bónus) | Entrega as notificações no telemóvel |

## Diagrama

> **Versão 1**, baseada nas user stories e nas propostas do grupo em [análise das regras em falta](../05_clarificacoes_cliente/analise_regras_em_falta.md). Pode mudar com as respostas do cliente.

![Diagrama de casos de uso](casos_de_uso.png)

## Casos de uso

📄 **Descrição de cada caso de uso** (modelo de Larman): [secção 3 do SRS](../../SRS.md#3-casos-de-uso-e-funcionalidades-do-sistema)

| Caso de uso | Ator(es) | US / Origem | Relações |
|---|---|---|---|
| Registar-se | Leitor | CL-01 (proposta: autorregisto) | — |
| Iniciar sessão | Leitor, Bibliotecário | Secção 3 (funcionalidades por papel) | — |
| Gerir dados pessoais, fotografia e interesses | Leitor | US1 | — |
| Consultar sugestões de livros | Leitor | US4 | — |
| Eliminar conta | Leitor | US5 | — |
| Consultar leitor por número | Bibliotecário | US2 | — |
| Pesquisar leitores | Bibliotecário | US3 | — |
| Pesquisar livros | Leitor | US11 | — |
| Ver detalhe de livro | Leitor, Bibliotecário | US10 | — |
| Registar livro | Bibliotecário | US6 | «include» Obter dados por ISBN |
| Obter dados por ISBN | Catálogos bibliográficos | US7 | incluído por Registar livro |
| Atualizar livro | Bibliotecário | US8 | — |
| Gerir exemplares e retirar de circulação | Bibliotecário | US9 | — |
| Requisitar livro | Leitor | US12 | estendido por Reservar livro |
| Reservar livro | Leitor | US16 | «extends» Requisitar livro (quando não há exemplares) |
| Consultar empréstimos e histórico | Leitor | US15 | estendido por Prolongar empréstimo |
| Prolongar empréstimo | Leitor | US15 | «extends» Consultar empréstimos |
| Consultar e cancelar reservas | Leitor | US17 | — |
| Devolver livro | Leitor, Bibliotecário | US13; CL-33 | «include» Calcular multa; estendido por Registar dano e Avaliar livro |
| Calcular multa | — (sistema) | US13 | incluído por Devolver livro |
| Registar dano com fotografias | Bibliotecário | US14 | «extends» Devolver livro |
| Confirmar levantamento | Bibliotecário | Secção 2 ("levantam-nos depois na biblioteca"); CL-33 | — |
| Marcar multa como paga | Bibliotecário | Secção 2 ("o bibliotecário apenas marca a multa como paga") | — |
| Expirar requisições e reservas | Tempo | US27; CL-32, CL-37 | — |
| Avaliar livro | Leitor | US18 | «extends» Devolver livro |
| Alterar ou eliminar avaliação | Leitor | US19 | — |
| Consultar avaliações do livro | Leitor | US20 | — |
| Marcar avaliação como útil | Leitor | US21 | — |
| Consultar Top 5 | Leitor, Bibliotecário | US22 | — |
| Denunciar comentário | Leitor | Secção 2 ("quando um comentário é denunciado") | — |
| Moderar comentários denunciados | Bibliotecário | Secção 2 | — |
| Receber notificações e abrir o ecrã *(bónus)* | Leitor, Bibliotecário, FCM | US23 | incluído pelos casos de notificação |
| Escolher tipos de notificação *(bónus)* | Leitor | US24 | — |
| Notificar empréstimo e devolução *(bónus)* | — (sistema) | US25 | «include» Receber notificações |
| Enviar lembrete e aviso de atraso *(bónus)* | Tempo | US26 | «include» Receber notificações |
| Notificar disponibilidade da reserva *(bónus)* | Tempo | US27 | «include» Receber notificações |

**Ficheiros:** `casos_de_uso.drawio` (editável) · `casos_de_uso.png` (exportado)
