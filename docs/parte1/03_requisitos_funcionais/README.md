# Requisitos funcionais

Cada requisito funcional tem: **identificador, ator, descrição, pré-condições, regras de negócio e critérios de aceitação verificáveis** (Enunciado, secção 4.1). Derivam das user stories da Parte 2 e das [clarificações com o cliente](../05_clarificacoes_cliente/clarificacoes.md).

Cada RF tem um código, um ator e uma frase verificável, como nos slides *Requisitos e Modelação* do docente; os critérios de aceitação usam o formato Dado / Quando / Então. Os casos de uso correspondentes estão descritos na [secção 3 do SRS](../../SRS.md#3-casos-de-uso-e-funcionalidades-do-sistema).

**Numeração:** `RF-xx` = número da US (RF-01 ↔ US1, …, RF-27 ↔ US27). Os RF-28 a RF-32 vêm do texto do enunciado, sem US própria (ver [user stories derivadas](../00_user_stories/user_stories.md)): RF-28 denúncia e moderação · RF-29 confirmar levantamento · RF-30 marcar multa como paga · RF-31 registar-se · RF-32 iniciar sessão.
**Regras de negócio:** `RN-xx.n` · **Critérios de aceitação:** `CA-xx.n`

| WP | Ficheiro | RF | Responsável | Estado |
|---|---|---|---|---|
| WP#1 — Leitores (+ acesso) | [RF_WP1_leitores.md](RF_WP1_leitores.md) | RF-01 a RF-05, RF-31, RF-32 | Diogo | 🔍 v1 em revisão |
| WP#2 — Livros e exemplares | [RF_WP2_livros.md](RF_WP2_livros.md) | RF-06 a RF-11 | Daniane | 🔍 v1 em revisão |
| WP#3 — Empréstimos e reservas | [RF_WP3_emprestimos.md](RF_WP3_emprestimos.md) | RF-12 a RF-17, RF-29, RF-30 | Guilherme | 🔍 v1 em revisão |
| WP#4 — Avaliações | [RF_WP4_avaliacoes.md](RF_WP4_avaliacoes.md) | RF-18 a RF-22, RF-28 | Daniel | 🔍 v1 em revisão |
| WP#5 — Notificações (bónus) | [RF_WP5_notificacoes.md](RF_WP5_notificacoes.md) | RF-23 a RF-27 | Todos | 🔍 v1 em revisão |
