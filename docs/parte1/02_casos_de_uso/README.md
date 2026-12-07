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

📄 **Descrição de cada caso de uso** (ator principal, pré-condições, pós-condição, requisitos, fluxo principal e fluxos alternativos, como nos slides do docente): [descricoes_casos_de_uso.md](descricoes_casos_de_uso.md). Também incluídas na secção 3 do SRS.

| ID | Caso de uso | Ator(es) | US / Origem | Relações |
|---|---|---|---|---|
| UC01 | Registar-se | Leitor | US-E1; CL-01 | — |
| UC02 | Iniciar sessão | Leitor, Bibliotecário | US-E2 | — |
| UC03 | Gerir dados pessoais, fotografia e interesses | Leitor | US1 | — |
| UC04 | Consultar sugestões de livros | Leitor | US4 | — |
| UC05 | Eliminar conta | Leitor | US5 | — |
| UC06 | Consultar leitor por número | Bibliotecário | US2 | — |
| UC07 | Pesquisar leitores | Bibliotecário | US3 | — |
| UC08 | Pesquisar livros | Leitor | US11 | — |
| UC09 | Ver detalhe de livro | Leitor, Bibliotecário | US10 | — |
| UC10 | Registar livro | Bibliotecário | US6 | «include» Obter dados por ISBN |
| UC11 | Obter dados por ISBN | Catálogos bibliográficos | US7 | incluído por Registar livro |
| UC12 | Atualizar livro | Bibliotecário | US8 | — |
| UC13 | Gerir exemplares e retirar de circulação | Bibliotecário | US9 | — |
| UC14 | Requisitar livro | Leitor | US12 | estendido por Reservar livro |
| UC15 | Reservar livro | Leitor | US16 | «extend» Requisitar livro (quando não há exemplares) |
| UC16 | Consultar empréstimos e histórico | Leitor | US15 | estendido por Prolongar empréstimo |
| UC17 | Prolongar empréstimo | Leitor | US15 | «extend» Consultar empréstimos |
| UC18 | Consultar e cancelar reservas | Leitor | US17 | — |
| UC19 | Confirmar levantamento | Bibliotecário | US-E3; CL-33 | — |
| UC20 | Devolver livro | Leitor, Bibliotecário | US13; CL-33 | «include» Calcular multa; estendido por Registar dano e Avaliar livro |
| UC21 | Calcular multa | — (sistema) | US13 | incluído por Devolver livro |
| UC22 | Registar dano com fotografias | Bibliotecário | US14 | «extend» Devolver livro |
| UC23 | Marcar multa como paga | Bibliotecário | US-E4 | — |
| UC24 | Expirar requisições e reservas | Tempo | US-E5; CL-32, CL-37 | — |
| UC25 | Avaliar livro | Leitor | US18 | «extend» Devolver livro |
| UC26 | Alterar ou eliminar avaliação | Leitor | US19 | — |
| UC27 | Marcar avaliação como útil | Leitor | US21 | — |
| UC28 | Consultar avaliações do livro | Leitor | US20 | — |
| UC29 | Consultar Top 5 | Leitor, Bibliotecário | US22 | — |
| UC30 | Denunciar comentário | Leitor | US-E6 | — |
| UC31 | Moderar comentários denunciados | Bibliotecário | US-E6 | — |
| UC32 | Receber notificações e abrir o ecrã *(bónus)* | Leitor, Bibliotecário, FCM | US23 | incluído pelos casos de notificação |
| UC33 | Escolher tipos de notificação *(bónus)* | Leitor | US24 | — |
| UC34 | Notificar empréstimo e devolução *(bónus)* | — (sistema) | US25 | «include» Receber notificações |
| UC35 | Enviar lembrete e aviso de atraso *(bónus)* | Tempo | US26 | «include» Receber notificações |
| UC36 | Notificar disponibilidade da reserva *(bónus)* | Tempo | US27 | «include» Receber notificações |

**Ficheiros:** `casos_de_uso.drawio` (editável) · `casos_de_uso.png` (exportado)
