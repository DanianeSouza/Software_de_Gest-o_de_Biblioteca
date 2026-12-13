# Requisitos funcionais

Cada requisito funcional tem: **identificador, ator, descrição, pré-condições, regras de negócio e critérios de aceitação verificáveis** (Enunciado, secção 4.1), mais a user story e o caso de uso de onde vem. Derivam das user stories da Parte 2 e das [clarificações com o cliente](../05_clarificacoes_cliente/clarificacoes.md).

Cada RF tem um código, um ator e uma frase verificável, como nos slides *Requisitos e Modelação* do docente; os critérios de aceitação usam o formato Dado / Quando / Então.

**RF e casos de uso não se repetem** (revisão do professor, 08/12/2026): o fluxo passo a passo (principal e alternativos) está só na [descrição do caso de uso](../02_casos_de_uso/descricoes_casos_de_uso.md) indicado na linha **Caso de uso** de cada RF. O RF fica com o que o caso de uso não tem: as **regras de negócio** e os **critérios de aceitação**.

**Numeração:** `RF-xx` = número da US (RF-01 ↔ US1, …, RF-27 ↔ US27). Os RF-28 a RF-32 vêm do texto do enunciado, sem US própria (ver [user stories derivadas](../00_user_stories/user_stories.md)): RF-28 denúncia e moderação · RF-29 emprestar automaticamente ao 1.º da lista de espera · RF-30 marcar multa como paga · RF-31 registar-se · RF-32 iniciar sessão.
**Regras de negócio:** `RN-xx.n` · **Critérios de aceitação:** `CA-xx.n`

| WP | Ficheiro | RF | Responsável | Estado |
|---|---|---|---|---|
| WP#1 — Leitores (+ acesso) | [RF_WP1_leitores.md](RF_WP1_leitores.md) | RF-01 a RF-05, RF-31, RF-32 | Diogo | ✅ v2 (respostas do cliente, 11/12) |
| WP#2 — Livros e exemplares | [RF_WP2_livros.md](RF_WP2_livros.md) | RF-06 a RF-11 | Daniane | ✅ v2 (respostas do cliente, 11/12) |
| WP#3 — Empréstimos e reservas | [RF_WP3_emprestimos.md](RF_WP3_emprestimos.md) | RF-12 a RF-17, RF-29, RF-30 | Guilherme | ✅ v2 (respostas do cliente, 11/12) |
| WP#4 — Avaliações | [RF_WP4_avaliacoes.md](RF_WP4_avaliacoes.md) | RF-18 a RF-22, RF-28 | Daniel | ✅ v2 (respostas do cliente, 11/12) |
| WP#5 — Notificações (bónus) | [RF_WP5_notificacoes.md](RF_WP5_notificacoes.md) | RF-23 a RF-27 | Todos | ✅ v2 (respostas do cliente, 11/12) |
