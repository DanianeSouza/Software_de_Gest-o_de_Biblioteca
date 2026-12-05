# Documentação por User Story (Parte 2)

Um ficheiro `USxx.md` por user story com: decisões de design e justificação, diagrama de sequência (quando a US envolve mais do que a app e a base de dados), rastreabilidade para a Parte 1, testes e evidência da demonstração (Enunciado, secção 7).

## Diagramas de sequência (v1 antecipada)

Feitos já na Parte 1 para ajudar no levantamento de requisitos e nas perguntas ao cliente. Seguem a notação UML de sequência (ator, página, classe, base de dados; mensagem síncrona e *return*) e a arquitetura dos labs (Página → Bloc → Repository → Supabase).

Ficheiro editável: [`diagramas_sequencia/diagramas_sequencia.drawio`](diagramas_sequencia/diagramas_sequencia.drawio) (uma página por US).

### US6/US7 — Registar livro a partir do ISBN (várias fontes)
![US6/US7](diagramas_sequencia/US06_US07_registar_livro_isbn.png)

### US12 — Requisitar livro (com concorrência)
![US12](diagramas_sequencia/US12_requisitar_livro.png)

### US13/US14 — Devolver livro (multa e dano)
![US13/US14](diagramas_sequencia/US13_US14_devolver_livro.png)

> Faltam (Fase 5): US1 e US8 (upload para o Storage), US4, US5, US15, US16, US18 e as do WP#5 (bónus).
