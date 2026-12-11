# User Stories

As 27 user stories do enunciado (§5), organizadas por Work Package, mais as user stories que o grupo derivou do texto do enunciado (§2) e que não estavam escritas como US.

Formato (slides *Requisitos e Modelação* do docente): **"Como &lt;papel&gt;, quero &lt;objetivo&gt;, para &lt;benefício&gt;"**. O "para" explica o valor de cada story e ajuda a priorizar. Nas US do enunciado, o texto original foi mantido e o grupo acrescentou o "para". Cada story tem prioridade, estimativa e ligação ao caso de uso e ao requisito funcional.

- **Prioridade (MoSCoW):** **M** = Must (obrigatório para a entrega) · **S** = Should · **C** = Could (bónus)
- **Estimativa:** pontos de esforço relativos (1 = muito simples … 8 = muito complexo), discutidos pelo grupo

---

## Acesso (transversal)

| US | User story | Prior. | Est. | Caso de uso | RF | Responsável |
|---|---|---|---|---|---|---|
| US-E1 | Como **visitante** quero criar uma conta de leitor, para poder requisitar livros. | M | 3 | Registar-se | RF-31 | Diogo |
| US-E2 | Como **leitor ou bibliotecário** quero iniciar sessão, para ver as funcionalidades do meu papel. | M | 3 | Iniciar sessão | RF-32 | Daniane |

## WP#1 — Leitores (Diogo)

| US | User story | Prior. | Est. | Caso de uso | RF |
|---|---|---|---|---|---|
| US1 | Como **Leitor** quero consultar e atualizar os meus dados pessoais, a minha fotografia e os meus interesses, para a biblioteca ter os meus dados certos e eu receber sugestões a meu gosto. | M | 3 | Gerir dados pessoais, fotografia e interesses | RF-01 |
| US2 | Como **Bibliotecário** quero consultar o detalhe de um leitor dado o seu número de leitor, para o atender ao balcão sabendo o que tem emprestado, reservado e por pagar. | M | 2 | Consultar leitor por número | RF-02 |
| US3 | Como **Bibliotecário** quero pesquisar leitores por nome, telemóvel ou email, para encontrar um leitor que não sabe o seu número. | M | 2 | Pesquisar leitores | RF-03 |
| US4 | Como **Leitor** quero receber sugestões de livros com base nos meus interesses, para descobrir livros de que vou gostar. | M | 3 | Consultar sugestões de livros | RF-04 |
| US5 | Como **Leitor** quero eliminar a minha conta, para os meus dados pessoais deixarem de ser guardados pela biblioteca (RGPD). | M | 5 | Eliminar conta | RF-05 |

## WP#2 — Livros e exemplares (Daniane)

| US | User story | Prior. | Est. | Caso de uso | RF |
|---|---|---|---|---|---|
| US6 | Como **Bibliotecário** quero registar um livro (ISBN, título, género, descrição, autor(es) e capa), para que fique disponível no catálogo. O ISBN tem de ser válido e único. | M | 3 | Registar livro | RF-06 |
| US7 | Como **Bibliotecário** quero introduzir apenas o ISBN e ver o título, os autores, a descrição e a capa preenchidos a partir de múltiplas fontes bibliográficas, para registar livros mais depressa e sem erros. | M | 8 | Obter dados por ISBN | RF-07 |
| US8 | Como **Bibliotecário** quero atualizar os dados de um livro, incluindo a capa, para corrigir erros e manter o catálogo atualizado. | M | 3 | Atualizar livro | RF-08 |
| US9 | Como **Bibliotecário** quero registar exemplares de um livro (código e estado de conservação) e retirar um exemplar de circulação, para saber quantas cópias há para emprestar e não emprestar as que estão em mau estado. | M | 3 | Gerir exemplares e retirar de circulação | RF-09 |
| US10 | Como **Leitor ou Bibliotecário** quero ver o detalhe de um livro dado o seu ISBN, para saber do que trata e se há exemplares disponíveis. | M | 2 | Ver detalhe de livro | RF-10 |
| US11 | Como **Leitor** quero pesquisar livros por género, por título ou por autor, para encontrar depressa o que quero ler. | M | 3 | Pesquisar livros | RF-11 |

## WP#3 — Empréstimos e reservas (Guilherme)

| US | User story | Prior. | Est. | Caso de uso | RF |
|---|---|---|---|---|---|
| US12 | Como **Leitor** quero requisitar um livro na app, para o garantir antes de ir à biblioteca levantá-lo. A requisição só é aceite se houver um exemplar disponível e se eu não tiver livros em atraso, não tiver multas por pagar e tiver no máximo 3 livros requisitados. A data de devolução é-me apresentada. | M | 8 | Requisitar livro | RF-12 |
| US13 | Como **Leitor** quero devolver um livro, para deixar de ser responsável por ele e ficar livre para requisitar outros. Se a devolução estiver atrasada, é calculada uma multa por cada dia de atraso. | M | 5 | Devolver livro; Calcular multa | RF-13 |
| US14 | Como **Bibliotecário** quero registar um dano num exemplar devolvido, com fotografias, retirando-o de circulação, para ter prova do estado em que foi devolvido e não o voltar a emprestar. | M | 5 | Registar dano com fotografias | RF-14 |
| US15 | Como **Leitor** quero ver os meus empréstimos ativos e o meu histórico, e prolongar um empréstimo por mais 15 dias, desde que não esteja em atraso e não haja reservas para esse livro, para controlar os meus prazos e ter mais tempo para ler sem ir à biblioteca. | M | 5 | Consultar empréstimos e histórico; Prolongar empréstimo | RF-15 |
| US16 | Como **Leitor** quero reservar um livro sem exemplares disponíveis, entrando numa lista de espera, para o conseguir assim que for devolvido. | M | 5 | Reservar livro | RF-16 |
| US17 | Como **Leitor** quero consultar e cancelar as minhas reservas, vendo a minha posição na fila, para saber quanto falta e libertar o lugar se já não quiser o livro. | M | 3 | Consultar e cancelar reservas | RF-17 |
| US-E3 | Como **sistema** quero emprestar automaticamente um exemplar que fica disponível ao 1.º leitor da lista de espera, para que as reservas sejam atendidas por ordem. | M | 3 | Atribuir livro ao 1.º da lista de espera | RF-29 |
| US-E4 | Como **Bibliotecário** quero marcar uma multa como paga, para que o leitor volte a poder requisitar e reservar. | M | 1 | Marcar multa como paga | RF-30 |
| US-E5 | Como **sistema (Tempo)** quero atualizar todos os dias a multa dos empréstimos em atraso, para que o leitor e o bibliotecário vejam sempre o valor em dívida. | M | 3 | Atualizar multas de empréstimos em atraso | RF-13 |

> **Respostas do cliente (11/12/2026).** O texto da US12 e da US27 fala em "levantar" o livro, mas o cliente esclareceu que a app não regista o levantamento: o empréstimo começa no pedido e uma reserva passa sozinha a empréstimo quando chega a vez do leitor (CL-32, CL-37, CL-79). Por isso a US-E3 e a US-E5 foram reescritas.

## WP#4 — Avaliações (Daniel)

| US | User story | Prior. | Est. | Caso de uso | RF |
|---|---|---|---|---|---|
| US18 | Como **Leitor** quero avaliar um livro ao devolvê-lo, com uma classificação de 1 a 5 estrelas e um comentário opcional, para ajudar outros leitores a escolher o que ler. | M | 3 | Avaliar livro | RF-18 |
| US19 | Como **Leitor** quero alterar ou eliminar uma avaliação prévia, para corrigir a minha opinião ou retirá-la. | M | 2 | Alterar ou eliminar avaliação | RF-19 |
| US20 | Como **Leitor** quero ver, no detalhe de um livro, a classificação média, o número de avaliações e a lista de comentários, ordenada pelos mais recentes ou pelos mais úteis, para decidir se o quero ler. | M | 3 | Consultar avaliações do livro | RF-20 |
| US21 | Como **Leitor** quero marcar uma avaliação de outro leitor como útil, para as melhores avaliações aparecerem primeiro. | M | 2 | Marcar avaliação como útil | RF-21 |
| US22 | Como **Leitor ou Bibliotecário** quero conhecer o Top 5 de livros mais bem avaliados, num período e, opcionalmente, num género, para descobrir os livros de que os leitores mais gostam. | M | 3 | Consultar Top 5 | RF-22 |
| US-E6 | Como **Leitor** quero denunciar um comentário ofensivo, e como **Bibliotecário** quero rever os comentários denunciados e decidir mantê-los ou removê-los, para que as avaliações se mantenham respeitosas. | M | 5 | Denunciar comentário; Moderar comentários denunciados | RF-28 |

## WP#5 — Notificações (bónus, todo o grupo)

| US | User story | Prior. | Est. | Caso de uso | RF |
|---|---|---|---|---|---|
| US23 | Como **Leitor ou Bibliotecário** quero receber notificações no meu telemóvel, mesmo com a app fechada, e ao tocar numa notificação abrir o ecrã a que ela se refere, para saber logo o que mudou sem ter de abrir a app. | C | 8 | Receber notificações e abrir o ecrã | RF-23 |
| US24 | Como **Leitor** quero escolher que tipos de notificação recebo (empréstimos, lembretes, reservas), para só receber os avisos que me interessam. | C | 2 | Escolher tipos de notificação | RF-24 |
| US25 | Como **Leitor** quero ser notificado quando me é emprestado um livro, com a data de devolução, e quando a devolução é registada, com o resumo e a multa, se existir, para ter um comprovativo de cada movimento. | C | 3 | Notificar empréstimo e devolução | RF-25 |
| US26 | Como **Leitor** quero ser lembrado um dia antes da data de devolução e avisado no primeiro dia de atraso, para não pagar multas por esquecimento. | C | 3 | Enviar lembrete e aviso de atraso | RF-26 |
| US27 | Como **Leitor** quero ser notificado quando a disponibilidade de um livro que reservei muda (quando fica disponível para levantamento e 12 horas antes de a reserva expirar), para não perder a minha vez. | C | 3 | Notificar disponibilidade da reserva | RF-27 |

---

## Resumo do esforço por WP

| WP | Responsável | US | Pontos |
|---|---|---|---|
| Acesso | Diogo / Daniane | 2 | 6 |
| WP#1 Leitores | Diogo | 5 | 15 |
| WP#2 Livros e exemplares | Daniane | 6 | 22 |
| WP#3 Empréstimos e reservas | Guilherme | 9 | 38 |
| WP#4 Avaliações | Daniel | 6 | 18 |
| WP#5 Notificações (bónus) | Todos | 5 | 19 |

> O WP#3 é claramente o mais pesado. Proposta: o "Acesso" (US-E1, US-E2) fica com Diogo e Daniane, e os colegas ajudam o Guilherme nas US-E3 a US-E5 (o enunciado diz que *"cada aluno ajuda os colegas nos restantes"*).
