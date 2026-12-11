# Matriz de rastreabilidade

**Responsável:** Daniane Souza (Team Leader)

Liga cada user story ao caso de uso, ao requisito funcional, aos requisitos não funcionais mais relevantes e às clarificações. Na Parte 2, cada US tem de mostrar rastreabilidade para os requisitos da Parte 1 (Enunciado, secção 7). A coluna "Card(s)" é preenchida na Parte 2.

**Documentos:** [user stories](00_user_stories/user_stories.md) · [casos de uso](02_casos_de_uso/descricoes_casos_de_uso.md) · [requisitos funcionais](03_requisitos_funcionais/README.md) · [RNF FURPS+](04_requisitos_nao_funcionais/RNF_FURPS.md) · [clarificações](05_clarificacoes_cliente/clarificacoes.md)

| US | Caso de uso | RF | RNF relacionados | Clarificações | WP | Seq. | Card(s) |
|---|---|---|---|---|---|---|---|
| US-E1 | UC01 Registar-se | RF-31 | F03–F05, F09, U01–U05 | CL-01, CL-02, CL-10, CL-15, CL-77 | Acesso | | |
| US-E2 | UC02 Iniciar sessão | RF-32 | F03, F09 | — | Acesso | | |
| US1 | UC03 Gerir dados pessoais, fotografia e interesses | RF-01 | F01, F04, P01, I03 | CL-10, CL-11, CL-15 | WP#1 | | |
| US2 | UC06 Consultar leitor por número | RF-02 | F01, F03, F08 | CL-02 | WP#1 | | |
| US3 | UC07 Pesquisar leitores | RF-03 | F01, F03, F08, P01 | — | WP#1 | | |
| US4 | UC04 Consultar sugestões de livros | RF-04 | P01, P03 | CL-11, CL-12 | WP#1 | | |
| US5 | UC05 Eliminar conta | RF-05 | F04, U07, R03 | CL-13, CL-14 | WP#1 | | |
| US6 | UC10 Registar livro | RF-06 | F03, U06 | CL-20, CL-23, CL-24, CL-28 | WP#2 | ✅ | |
| US7 | UC11 Obter dados por ISBN | RF-07 | R04, P04, S04, IF01 | CL-21, CL-22, CL-23 | WP#2 | ✅ | |
| US8 | UC12 Atualizar livro | RF-08 | P01, I03 | CL-28 | WP#2 | | |
| US9 | UC13 Gerir exemplares e retirar de circulação | RF-09 | R01 | CL-25, CL-26, CL-27, CL-70 | WP#2 | | |
| US10 | UC09 Ver detalhe de livro | RF-10 | F02, R06, P02 | — | WP#2 | | |
| US11 | UC08 Pesquisar livros | RF-11 | F02, R06, P01, P03 | — | WP#2 | | |
| US12 | UC14 Requisitar livro | RF-12 | R01–R03, P05 | CL-25, CL-31, CL-32, CL-35, CL-40, CL-71, CL-79 | WP#3 | ✅ | |
| US13 | UC20 Devolver livro · UC21 Calcular multa | RF-13 | R02, R03, S05, IF03 | CL-30, CL-33, CL-38, CL-39, CL-72, CL-76 | WP#3 | ✅ | |
| US14 | UC22 Registar dano com fotografias | RF-14 | F01, P01, I03 | CL-38 | WP#3 | ✅ | |
| US15 | UC16 Consultar empréstimos · UC17 Prolongar empréstimo | RF-15 | F01, R02 | CL-34, CL-74 | WP#3 | | |
| US16 | UC15 Reservar livro | RF-16 | R02, R03 | CL-35, CL-36, CL-37, CL-75 | WP#3 | | |
| US17 | UC18 Consultar e cancelar reservas | RF-17 | F01 | — | WP#3 | | |
| US-E3 | UC19 Atribuir livro ao 1.º da lista de espera | RF-29 | R01–R03 | CL-37 | WP#3 | | |
| US-E4 | UC23 Marcar multa como paga | RF-30 | F03 | CL-73 | WP#3 | | |
| US-E5 | UC24 Atualizar multas de empréstimos em atraso | RF-13 | R02, R03, S05 | CL-30, CL-39, CL-72 | WP#3 | | |
| US18 | UC25 Avaliar livro | RF-18 | F03, R02 | CL-50, CL-51, CL-52 | WP#4 | | |
| US19 | UC26 Alterar ou eliminar avaliação | RF-19 | F03 | CL-50 | WP#4 | | |
| US20 | UC28 Consultar avaliações do livro | RF-20 | F02, P01 | — | WP#4 | | |
| US21 | UC27 Marcar avaliação como útil | RF-21 | F03 | CL-55 | WP#4 | | |
| US22 | UC29 Consultar Top 5 | RF-22 | P03 | CL-56, CL-57 | WP#4 | | |
| US-E6 | UC30 Denunciar comentário · UC31 Moderar comentários | RF-28 | F03, U07 | CL-52, CL-53, CL-54 | WP#4 | | |
| US23 | UC32 Receber notificações e abrir o ecrã | RF-23 | IF02 | CL-61, CL-62 | WP#5 | | |
| US24 | UC33 Escolher tipos de notificação | RF-24 | IF02 | — | WP#5 | | |
| US25 | UC34 Notificar empréstimo e devolução | RF-25 | IF02 | — | WP#5 | | |
| US26 | UC35 Enviar lembrete e aviso de atraso | RF-26 | IF02 | CL-60 | WP#5 | | |
| US27 | UC36 Notificar disponibilidade da reserva | RF-27 | IF02 | CL-37, CL-79 | WP#5 | | |

**RNF transversais** (aplicam-se a todas as US): S01 (cobertura ≥ 60%), S02, S03, S06, D01–D03, I01, I02, FI01–FI03, U01–U05, U08, F06, F07, R05, R07.

## Verificação

- [x] Todas as US têm caso de uso e RF.
- [x] Todos os casos de uso (UC01–UC36) aparecem em pelo menos uma US.
- [x] Todos os RF (RF-01–RF-32) aparecem na matriz.
- [x] Todos os RNF (47) aparecem na matriz ou nos transversais (numeração v3, depois da revisão do professor).
- [x] Coluna "Clarificações" atualizada com as respostas do cliente (11/12/2026).
- [ ] Preencher "Card(s)" na Parte 2.
