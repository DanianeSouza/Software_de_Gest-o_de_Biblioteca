# Documentação por User Story (Parte 2)

Um ficheiro `USxx.md` por user story com: decisões de design e justificação, diagrama de sequência (quando a US envolve mais do que a app e a base de dados), rastreabilidade para a Parte 1, testes e evidência da demonstração (Enunciado, secção 7).

## User stories

| US | Ficheiro | Card |
|---|---|---|
| US6 — Registar livro | [US06.md](US06.md) | 31 |
| US7 — Preencher dados por ISBN | [US07.md](US07.md) | 32 |
| US8 — Atualizar livro (sem a capa) | [US08.md](US08.md) | 33 |
| US9 — Exemplares | [US09.md](US09.md) | 34 |
| US10 — Detalhe do livro (com Realtime) | [US10.md](US10.md) | 35 |
| US11 — Pesquisar livros | [US11.md](US11.md) | 36 |
| Cópias locais para consulta sem rede | [CARD60_copias_locais.md](CARD60_copias_locais.md) | 60 |

## Diagramas de sequência (v1 antecipada)

> **v2 (11/12/2026):** atualizados com as respostas do cliente: a requisição cria logo o empréstimo (não há levantamento), a multa é de 0,15 €/dia sem máximo e já existe antes da devolução, e na devolução o exemplar passa logo ao 1.º da lista de espera. No registo por ISBN, o bibliotecário escolhe o valor de cada fonte.

Feitos já na Parte 1 para ajudar no levantamento de requisitos e nas perguntas ao cliente. Seguem a notação UML de sequência (ator, página, classe, base de dados; mensagem síncrona e *return*) e a arquitetura dos labs (Página → Bloc → Repository → Supabase).

Ficheiro editável: [`diagramas_sequencia/diagramas_sequencia.drawio`](diagramas_sequencia/diagramas_sequencia.drawio) (uma página por US).

### US6/US7 — Registar livro a partir do ISBN (várias fontes)
> **v3 (25/12/2026):** com os nomes da implementação (`LivroFormIsbnSubmetido`, `obter-dados-isbn`, `registar_livro` com `p_origens`) e as fontes indisponíveis.
![US6/US7](diagramas_sequencia/US06_US07_registar_livro_isbn.png)

### US10 — Detalhe do livro com disponibilidade ao vivo (Supabase Realtime)
![US10](diagramas_sequencia/US10_detalhe_livro_realtime.png)

### US12 — Requisitar livro (com concorrência)
![US12](diagramas_sequencia/US12_requisitar_livro.png)

### US13/US14 — Devolver livro (multa, dano e lista de espera)
![US13/US14](diagramas_sequencia/US13_US14_devolver_livro.png)

> Faltam (Fase 5): US1 e US8 (upload para o Storage), US4, US5, US15, US16, US18 e as do WP#5 (bónus).
