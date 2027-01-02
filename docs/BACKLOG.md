# Backlog do Projeto — Software de Gestão de Biblioteca

**UC:** Computação Móvel — 2º ano Desenvolvimento de Software (ISTEC) — 2026/2027
**Docente:** Carlos Alves
**Referências:** slides *Requisitos e Modelação* e template *Especificação de Requisitos* (Prof. Carlos Alves); Larman, *Applying UML and Patterns*, cap. 6

---

## 1. Equipa — papéis e Work Packages

> Distribuição confirmada pelo grupo. O WP acompanha o papel: Base de Dados fica com o WP#3 e Segurança com o WP#1.

| Elemento | Nº | Papel (transversal) | WP (dono, avaliação individual) |
|---|---|---|---|
| Daniane Souza | 2025055 | **Team Leader** | WP#2 — Livros e exemplares |
| Daniel Souza | 2025057 | **Design** (UML / UI) | WP#4 — Avaliações |
| Diogo Santos | 2025001 | **Segurança** (RGPD / RLS) | WP#1 — Leitores |
| Guilherme Gomes | 2025132 | **Base de Dados** | WP#3 — Empréstimos e reservas |
| Todos (rotativo) | — | **Revisor** | WP#5 — Notificações (bónus, todo o grupo) |

**Porquê esta combinação:**
- Base de Dados ↔ WP#3: os empréstimos têm o problema de concorrência (um exemplar emprestado a duas pessoas) e as regras de prazos/multas no servidor. Tudo isto é trabalho de base de dados.
- Segurança ↔ WP#1: os dados pessoais, a fotografia e o histórico do leitor são o centro do RGPD, e eliminar a conta também.
- Team Leader ↔ WP#2: o WP#2 é o "fornecedor" dos outros (sem livros nem exemplares não há empréstimos nem avaliações) e tem a integração com as APIs externas.
- Design ↔ WP#4: avaliações, comentários e Top 5 são o WP com mais ecrãs de apresentação.
- **Revisor rotativo:** ninguém revê o próprio trabalho. A regra é: **quem faz um card não o move para "Concluído"; outro elemento revê.**

---

## 2. Configuração do GitHub Project

**Colunas (Status):** `Backlog` → `A fazer` → `Em curso` → `Em revisão` → `Concluído`

**Labels a criar no repositório:**

| Label | Cor sugerida | Uso |
|---|---|---|
| `setup` | cinzento | Configuração do repositório e do board |
| `documentação` | azul | Textos e documentos |
| `diagrama` | roxo | Diagramas UML |
| `requisitos` | verde | Requisitos funcionais / não funcionais |
| `clarificação` | amarelo | Perguntas ao cliente |
| `revisão` | laranja | Revisão cruzada e entrega |
| `parte-1` | preto | Tudo o que pertence à 1ª entrega |
| `design` | rosa | UI/UX e guia visual |
| `base-de-dados` | castanho | Tabelas, migrações, dados iniciais |
| `segurança` | vermelho | RLS, Storage, RGPD |
| `frontend` | azul-claro | App Flutter |
| `backend` | verde-escuro | Edge Functions e funções SQL |
| `testes` | verde-claro | Testes automáticos e cobertura |
| `apresentação` | dourado | Slides, demo e defesa |
| `fase-2` … `fase-8` | — | Fase do projeto |
| `bug` | vermelho | Defeitos encontrados |
| `WP#1` `WP#2` `WP#3` `WP#4` `WP#5` | — | Identificar o Work Package |

**Campos personalizados do Project (opcional, mas útil):**
- `Papel` (single select): Team Leader / Design / Base de Dados / Segurança / Revisor
- `Prazo` (date)

---

## 3. Fases do projeto

O professor não faz sprints, por isso o projeto avança do início ao fim por fases. **Segurança e testes não são fases no fim:** acompanham o trabalho desde a base de dados (RLS ativa logo na criação das tabelas) e cada US só está concluída com testes.

| Fase | Conteúdo | Cards | Quem |
|---|---|---|---|
| 1 | Documentação — Parte 1 (**1ª entrega**) | 01–14 | Todos |
| 2 | Design de UI/UX | 15–16 | Daniel |
| 3 | Base de dados, RLS e Storage | 17–21 | Guilherme + Diogo |
| 4 | Esqueleto da app Flutter, autenticação, tema, testes/CI | 22–25 | Daniane (+ Daniel, Diogo) |
| 5 | Desenvolvimento por WP (backend + frontend + testes de cada US) | 26–48 | Cada um no seu WP |
| 6 | WP#5 Notificações (bónus) | 49–54 | Todos |
| 7 | Integração e qualidade | 55–56 | Todos |
| 8 | Documentação final, apresentação e defesa (**2ª entrega**) | 57–59 | Todos |

> **Documentação:** o professor não quer relatório; acompanha tudo **no repositório**. Todos os diagramas são feitos em **draw.io** e guardados em `.drawio` (editável) + `.png` (para aparecer no GitHub). O `README.md` é o índice.

---

## 4. Cards

> Formato de cada card: **Título** · **Tipo (labels)** · **Responsável** · **Revisor** · **Descrição** · **Checklist** · **Critério de conclusão** · **Depende de**
> No GitHub, o título vai para o título da issue; o resto vai para a descrição (as `- [ ]` viram checklist). Na Fase 5, cada linha das tabelas é um card: o texto da "Regra para todos os cards desta fase" vai para a descrição de cada um, mais a coluna "Específico".

## FASE 1 — Documentação (Parte 1)

### CARD 01 — Estruturar o repositório e o board

- **Tipo:** `setup` `parte-1`
- **Responsável:** Daniane (Team Leader)
- **Revisor:** Guilherme
- **Descrição:** Preparar o repositório Git e o GitHub Project para o grupo começar a trabalhar.
- **Checklist:**
  - [ ] Adicionar os 3 colegas como colaboradores do repositório
  - [ ] Criar o GitHub Project (Board) com as colunas da secção 2
  - [ ] Criar as labels da secção 2
  - [ ] Criar `README.md` com a identificação do grupo, da UC e do docente
  - [ ] Fazer commit da estrutura de pastas e ficheiros base (ver `README.md`):
    ```
    README.md            ← índice de toda a documentação
    CONTRIBUTING.md
    .gitignore
    docs/
    ├── BACKLOG.md
    ├── enunciado/
    ├── parte1/
    │   ├── 01_modelo_dominio/
    │   ├── 02_casos_de_uso/
    │   ├── 03_requisitos_funcionais/
    │   ├── 04_requisitos_nao_funcionais/
    │   ├── 05_clarificacoes_cliente/
    │   └── rastreabilidade.md
    ├── design/  base_de_dados/  seguranca/  testes/  parte2/
    app/                 ← projeto Flutter (Fase 4)
    supabase/            ← migrações SQL e Edge Functions (Fase 3)
    ```
  - [ ] Colocar o enunciado em PDF em `docs/enunciado/`
- **Critério de conclusão:** os 4 elementos conseguem fazer push e veem o board com as colunas e as labels.
- **Depende de:** —

---

### CARD 02 — Definir as regras de trabalho em Git

- **Tipo:** `setup` `documentação` `parte-1`
- **Responsável:** Daniane (Team Leader)
- **Revisor:** Diogo
- **Descrição:** Documentar no `CONTRIBUTING.md` como o grupo trabalha no repositório, para evitar conflitos e trabalho perdido.
- **Checklist:**
  - [ ] Branch principal `main` protegida: ninguém faz push direto, tudo entra por Pull Request
  - [ ] Nome dos branches: `docs/<tema>` (ex.: `docs/modelo-dominio`) e mais tarde `feat/wp1-<tema>`
  - [ ] Mensagens de commit: `docs: ...`, `feat: ...`, `fix: ...`, `test: ...`
  - [ ] Cada Pull Request liga ao card (`Closes #nº`) e precisa da aprovação de 1 revisor
  - [ ] Ferramenta dos diagramas: **draw.io (diagrams.net)**. Guardar sempre o ficheiro `.drawio` (editável) **e** o `.png` exportado
- **Critério de conclusão:** `CONTRIBUTING.md` no `main` e lido por todos (cada um deixa um 👍 no PR).
- **Depende de:** CARD 01

---

### CARD 03 — Levantar as perguntas para o cliente (clarificações)

- **Tipo:** `clarificação` `documentação` `parte-1`
- **Responsável:** Daniane (Team Leader), com contributos de todos
- **Revisor:** Todos
- **Descrição:** O enunciado (secção 4.2) diz: *"Não assumam nada: perguntem ao cliente e registem as respostas."* Cada elemento acrescenta as perguntas do seu WP. A Team Leader junta tudo e envia ao docente/cliente. As respostas ficam registadas porque os RF e os RNF têm de as citar como origem.
- **Nota:** no PDF, a lista "Exemplos de perguntas que se espera que surjam" está vazia. Confirmar com o professor Carlos se falta conteúdo.
- **Checklist:**
  - [ ] Cada elemento revê as perguntas do seu WP em `docs/parte1/05_clarificacoes_cliente/clarificacoes.md` e acrescenta as que faltarem
  - [ ] Cada elemento revê as propostas do seu WP em `analise_regras_em_falta.md`
  - [ ] Enviar as perguntas ao professor Carlos, apresentando para cada uma a **proposta** do grupo para validação (estado 📨)
  - [ ] Registar as respostas, com data (estado ✅)
  - [ ] Avisar os responsáveis dos CARDs 04–11 das respostas que mudam o seu trabalho
- **Critério de conclusão:** todas as perguntas 🔴 da análise estão respondidas e registadas em `clarificacoes.md`.
- **Depende de:** CARD 01

---

### CARD 04 — Modelo de domínio

- **Tipo:** `diagrama` `parte-1`
- **Responsável:** Guilherme (Base de Dados), com Daniel (Design)
- **Revisor:** Daniane
- **Descrição:** Modelo Conceptual de Domínio em UML (diagrama de classes conceptual): conceitos, atributos, associações e multiplicidades. **Sem detalhes de implementação** (sem chaves, sem tipos de dados, sem tecnologia). Notação pedida pelo professor (aula de 24/11): `- atributo`, `[0..1]` opcional, `[1..n]` multivalor, `/ atributo` derivado e `«enumeration»` ligada por seta a tracejado. Passos: 1.º identificar classes, 2.º atributos, 3.º relações, 4.º multiplicidades.
- **Checklist:**
  - [ ] Cada dono de WP lista os conceitos do seu WP e entrega-os ao Guilherme:
    - WP#1: Leitor, Bibliotecário, Interesse
    - WP#2: Livro, Autor, Género, Exemplar, Fonte bibliográfica / Proveniência dos dados
    - WP#3: Empréstimo, Reserva (lista de espera), Multa, Dano (com fotografias)
    - WP#4: Avaliação, Marcação "útil", Denúncia
    - WP#5 (bónus): Notificação, Preferências de notificação
  - [ ] Identificar as enumerações (estados e tipos) e os atributos derivados (/)
  - [ ] Indicar as multiplicidades em todas as associações
  - [ ] Confirmar que não há chaves, tipos de dados nem nomes de tecnologia
  - [ ] Exportar `modelo_dominio.drawio` + `modelo_dominio.png`
- **Critério de conclusão:** o diagrama cobre os conceitos de todos os WP implementados (WP#1–#4, e o WP#5 se fizermos o bónus) e foi aprovado pelo revisor.
- **Depende de:** CARD 03 (algumas respostas mudam o modelo, por exemplo "avaliação por empréstimo ou por livro")

---

### CARD 05 — Diagrama de casos de uso

- **Tipo:** `diagrama` `parte-1`
- **Responsável:** Daniel (Design)
- **Revisor:** Diogo
- **Descrição:** Diagrama UML de casos de uso com todos os atores e relações (associação, generalização, `«include»`, `«extend»`), segundo os slides *Requisitos e Modelação* do docente.
- **Checklist:**
  - [ ] Atores principais: **Leitor**, **Bibliotecário**
  - [ ] Atores secundários/sistema: **Catálogos bibliográficos** (Google Books, Open Library), **Tempo** (lembretes, avisos de atraso, expiração de reservas), **Serviço de notificações (FCM)** se fizermos o bónus
  - [ ] Avaliar uma generalização "Utilizador" → Leitor / Bibliotecário (para casos comuns como "Ver detalhe de livro" ou "Ver Top 5")
  - [ ] Um caso de uso por cada US 1–22 (e 23–27 se fizermos o bónus)
  - [ ] Relações a considerar, por exemplo: *Devolver livro* `«include»` *Calcular multa*; *Registar dano* `«extend»` *Devolver livro*; *Avaliar livro* `«extend»` *Devolver livro*; *Registar livro* `«include»` *Obter dados por ISBN*
  - [ ] Exportar `casos_de_uso.drawio` + `casos_de_uso.png`
- **Critério de conclusão:** todas as US do grupo aparecem no diagrama e cada caso de uso tem um RF correspondente (cruzar com os CARDs 06–09).
- **Depende de:** CARD 03

---

### CARD 06 — Requisitos funcionais WP#1 (Leitores)

- **Tipo:** `requisitos` `WP#1` `parte-1`
- **Responsável:** Diogo (dono do WP#1)
- **Revisor:** Daniel
- **Descrição:** Escrever os RF das US 1–5. Cada RF tem: **identificador, ator, descrição, pré-condições, regras de negócio e critérios de aceitação verificáveis**. Pode seguir-se a estrutura de Larman, cap. 6 (pré-condição, cenário principal, cenário secundário, pós-condição) dentro da descrição.
- **Checklist:**
  - [ ] RF-01 Consultar/atualizar dados pessoais, fotografia e interesses (US1)
  - [ ] RF-02 Consultar o detalhe de um leitor pelo número (US2)
  - [ ] RF-03 Pesquisar leitores por nome, telemóvel ou email (US3)
  - [ ] RF-04 Sugestões de livros por interesses (US4)
  - [ ] RF-05 Eliminar conta (US5)
  - [ ] Cada critério de aceitação é testável (ex.: "Dado... Quando... Então...")
  - [ ] Citar as clarificações usadas (`CL-xx`)
- **Critério de conclusão:** ficheiro `03_requisitos_funcionais/RF_WP1_leitores.md` revisto e aprovado.
- **Depende de:** CARD 03

---

### CARD 07 — Requisitos funcionais WP#2 (Livros e exemplares)

- **Tipo:** `requisitos` `WP#2` `parte-1`
- **Responsável:** Daniane (dona do WP#2)
- **Revisor:** Guilherme
- **Descrição:** RF das US 6–11, no mesmo formato do CARD 06.
- **Checklist:**
  - [ ] RF-06 Registar livro, com ISBN válido e único (US6)
  - [ ] RF-07 Preencher dados por ISBN a partir de várias fontes, indicando a origem de cada dado e permitindo correção (US7)
  - [ ] RF-08 Atualizar livro, incluindo a capa (US8)
  - [ ] RF-09 Registar exemplares e retirar de circulação (US9)
  - [ ] RF-10 Ver o detalhe de um livro por ISBN (US10)
  - [ ] RF-11 Pesquisar livros por género, título ou autor (US11)
  - [ ] Regra de negócio explícita: validação do dígito de controlo do ISBN
  - [ ] Citar as clarificações usadas (`CL-xx`)
- **Critério de conclusão:** ficheiro `03_requisitos_funcionais/RF_WP2_livros.md` revisto e aprovado.
- **Depende de:** CARD 03

---

### CARD 08 — Requisitos funcionais WP#3 (Empréstimos e reservas)

- **Tipo:** `requisitos` `WP#3` `parte-1`
- **Responsável:** Guilherme (dono do WP#3)
- **Revisor:** Daniane
- **Descrição:** RF das US 12–17, no mesmo formato do CARD 06. É o WP com mais regras de negócio, por isso todas têm de ficar explícitas.
- **Checklist:**
  - [ ] RF-12 Requisitar livro: exemplar disponível, sem atrasos, sem multas, máximo 3 livros; mostrar a data de devolução (US12)
  - [ ] RF-13 Devolver livro, com multa por dia de atraso (US13)
  - [ ] RF-14 Registar dano com fotografias e retirar o exemplar de circulação (US14)
  - [ ] RF-15 Ver empréstimos ativos e histórico, e prolongar +15 dias (sem atraso e sem reservas) (US15)
  - [ ] RF-16 Reservar livro sem exemplares disponíveis, com lista de espera (US16)
  - [ ] RF-17 Consultar/cancelar reservas e ver a posição na fila (US17)
  - [ ] Regra de negócio: dois pedidos simultâneos para o mesmo exemplar, só um é aceite
  - [ ] Regra de negócio: prazos e multas calculados no servidor, iguais para todos
  - [ ] Citar as clarificações usadas (`CL-xx`)
- **Critério de conclusão:** ficheiro `03_requisitos_funcionais/RF_WP3_emprestimos.md` revisto e aprovado.
- **Depende de:** CARD 03

---

### CARD 09 — Requisitos funcionais WP#4 (Avaliações)

- **Tipo:** `requisitos` `WP#4` `parte-1`
- **Responsável:** Daniel (dono do WP#4)
- **Revisor:** Diogo
- **Descrição:** RF das US 18–22, no mesmo formato do CARD 06.
- **Checklist:**
  - [ ] RF-18 Avaliar livro ao devolver (1–5 estrelas, comentário opcional) (US18)
  - [ ] RF-19 Alterar/eliminar a própria avaliação (US19)
  - [ ] RF-20 Ver média, nº de avaliações e comentários (recentes / mais úteis) (US20)
  - [ ] RF-21 Marcar a avaliação de outro leitor como útil (US21)
  - [ ] RF-22 Top 5 por período e, opcionalmente, por género (US22)
  - [ ] RF-28 (vem do enunciado, sem US): **denunciar comentário** e **bibliotecário moderar comentário denunciado**
  - [ ] Regra de negócio: só avalia quem já requisitou o livro
  - [ ] Citar as clarificações usadas (`CL-xx`)
- **Critério de conclusão:** ficheiro `03_requisitos_funcionais/RF_WP4_avaliacoes.md` revisto e aprovado.
- **Depende de:** CARD 03

---

### CARD 10 — Requisitos funcionais WP#5 (Notificações, bónus) — opcional

- **Tipo:** `requisitos` `WP#5` `parte-1`
- **Responsável:** Todos (a Team Leader distribui)
- **Revisor:** Daniane
- **Descrição:** Só se o grupo decidir fazer o bónus. RF das US 23–27.
- **Checklist:**
  - [ ] Decidir em reunião se fazemos o WP#5
  - [ ] RF-23 Receber notificação com a app fechada; tocar abre o ecrã certo
  - [ ] RF-24 Escolher os tipos de notificação
  - [ ] RF-25 Notificar empréstimo e devolução (com multa)
  - [ ] RF-26 Lembrete 1 dia antes; aviso no 1º dia de atraso
  - [ ] RF-27 Notificar disponibilidade da reserva e 12 h antes de expirar
- **Critério de conclusão:** `03_requisitos_funcionais/RF_WP5_notificacoes.md` aprovado, ou card fechado com a decisão "não fazemos".
- **Depende de:** CARD 03

---

### CARD 11 — Requisitos não funcionais (FURPS+)

- **Tipo:** `requisitos` `parte-1`
- **Responsável:** Diogo (Segurança), com todos
- **Revisor:** Guilherme
- **Descrição:** O enunciado **não lista** RNF. Temos de os extrair do texto, classificá-los em FURPS+ e torná-los **mensuráveis**. Cada RNF indica a **frase do enunciado** ou a **clarificação (CL-xx)** de onde saiu. Formato sugerido: `ID | Categoria | Requisito | Métrica | Origem`.
- **Checklist — pistas do enunciado por categoria:**
  - [ ] **F — Funcionalidade / Segurança:** RGPD; o catálogo é público, mas os dados, a foto e o histórico do leitor só são visíveis pelo próprio e pelos bibliotecários; funcionalidades diferentes conforme o papel
  - [ ] **U — Usabilidade:** muitos leitores têm mais de 65 anos e alguns têm dificuldades de visão (tamanho de letra, contraste, áreas de toque)
  - [ ] **R — Fiabilidade:** nunca dois empréstimos ativos do mesmo exemplar; regras de prazos e multas que não podem ser contornadas
  - [ ] **P — Desempenho:** tarifários com poucos dados (imagens comprimidas, paginação); rede fraca (cache, comportamento offline)
  - [ ] **S — Suportabilidade:** código organizado e documentado; **testes automáticos ≥ 60%** de cobertura na app; possibilidade de acrescentar novas fontes bibliográficas
  - [ ] **+ Design:** Flutter, Bloc/Cubit, Clean Architecture (como nos labs do prof. Carlos)
  - [ ] **+ Implementação:** backend Supabase; regras de negócio no servidor (Edge Functions / funções SQL); código e esquema da BD no Git
  - [ ] **+ Interface:** Google Books e Open Library; FCM (bónus)
  - [ ] **+ Físicos:** telemóveis e tablets Android e iPhone (a versão para computador não é avaliada, CL-80)
- **Critério de conclusão:** `04_requisitos_nao_funcionais/RNF_FURPS.md` com todos os RNF mensuráveis e com origem indicada.
- **Depende de:** CARD 03

---

### CARD 12 — Rastreabilidade (US ↔ casos de uso ↔ RF ↔ RNF)

- **Tipo:** `documentação` `parte-1`
- **Responsável:** Daniane (Team Leader)
- **Revisor:** Daniel
- **Descrição:** Matriz que liga cada US ao seu caso de uso, ao seu RF e aos RNF que lhe dizem respeito. Na Parte 2, cada US tem de mostrar "rastreabilidade para os requisitos da Parte 1", e esta tabela poupa muito trabalho nessa altura.
- **Checklist:**
  - [ ] Tabela `US | Caso de uso | RF | RNF | Clarificações | WP | Responsável`
  - [ ] Nenhuma US sem RF, e nenhum caso de uso sem RF
- **Critério de conclusão:** `docs/parte1/rastreabilidade.md` completo.
- **Depende de:** CARDs 05–11

---

### CARD 13 — Revisão cruzada e consistência

- **Tipo:** `revisão` `parte-1`
- **Responsável:** Revisor (rotativo; cada um revê o WP de outro colega, como indicado em cada card)
- **Revisor:** —
- **Descrição:** Verificar que todos os artefactos "falam a mesma língua".
- **Checklist:**
  - [ ] Os nomes dos conceitos são iguais no modelo de domínio, nos casos de uso e nos RF
  - [ ] Todos os RF têm critérios de aceitação verificáveis
  - [ ] Todos os RNF têm métrica e origem
  - [ ] O modelo de domínio não tem detalhes de implementação
  - [ ] Ortografia e formatação uniformes
- **Critério de conclusão:** todos os PR da Parte 1 aprovados e no `main`.
- **Depende de:** CARDs 04–12

---

### CARD 14 — Publicar a documentação da Parte 1 no repositório (entrega)

- **Tipo:** `documentação` `revisão` `parte-1`
- **Responsável:** Daniane (Team Leader)
- **Revisor:** Todos
- **Descrição:** O professor **não quer relatório**: acompanha a documentação diretamente no repositório. A "entrega" é o repositório organizado, com o `README.md` a servir de índice para todos os artefactos.
- **Checklist:**
  - [ ] `README.md` com links a funcionar para o modelo de domínio, os casos de uso, os RF, os RNF, as clarificações e a rastreabilidade
  - [ ] Todos os diagramas no repositório em `.drawio` (editável) **e** `.png` (para se verem no GitHub)
  - [ ] As imagens `.png` aparecem dentro dos `.md` respetivos
  - [ ] Criar a tag Git `parte1-entrega` no commit entregue
  - [ ] Dar acesso ao repositório ao professor Carlos Alves (ou enviar o link)
- **Critério de conclusão:** o professor consegue navegar por toda a Parte 1 a partir do `README.md`.
- **Depende de:** CARD 13

---

## FASE 2 — Design de UI/UX

### CARD 15 — Guia visual acessível

- **Tipo:** `design` `fase-2`
- **Responsável:** Daniel (Design)
- **Revisor:** Diogo
- **Descrição:** Definir as regras visuais da app. Muitos leitores têm mais de 65 anos e alguns veem mal, por isso a acessibilidade vem primeiro. Estas regras vão ser os RNF de Usabilidade em prática.
- **Checklist:**
  - [ ] Paleta de cores com contraste mínimo **4.5:1** (WCAG AA) e modo claro/escuro
  - [ ] Tipografia: texto base ≥ 16, títulos, e suporte ao aumento de letra do sistema
  - [ ] Áreas de toque ≥ 48×48
  - [ ] Ícones sempre acompanhados de texto
  - [ ] Componentes base: botão, campo, cartão de livro, lista, mensagens de erro, estados vazios e de carregamento
  - [ ] Guardar em `docs/design/guia_visual.md`
- **Critério de conclusão:** guia aprovado e partilhado por todos.
- **Depende de:** CARD 11

---

### CARD 16 — Wireframes dos ecrãs

- **Tipo:** `design` `fase-2`
- **Responsável:** Daniel (Design); cada dono de WP valida os ecrãs do seu WP
- **Revisor:** Daniane
- **Descrição:** Esboço de todos os ecrãs e da navegação, separando o que vê o Leitor do que vê o Bibliotecário (é a mesma app, com funcionalidades por papel).
- **Checklist:**
  - [ ] Comuns: login, registo, menu/navegação por papel
  - [ ] WP#1: perfil, editar dados/foto/interesses, sugestões, pesquisa e detalhe de leitor (bibliotecário)
  - [ ] WP#2: catálogo/pesquisa, detalhe do livro, registo por ISBN (com origem de cada dado), exemplares
  - [ ] WP#3: requisitar, os meus empréstimos/histórico, prolongar, devolução, registo de dano, reservas
  - [ ] WP#4: avaliar, lista de comentários, denúncia/moderação, Top 5
  - [ ] Mapa de navegação
  - [ ] Guardar em `docs/design/wireframes/` (`.drawio` + `.png`, ou link do Figma)
- **Critério de conclusão:** cada dono de WP aprovou os seus ecrãs.
- **Depende de:** CARD 15

---

## FASE 3 — Base de dados e segurança

### CARD 17 — Modelo relacional de dados

- **Tipo:** `diagrama` `base-de-dados` `fase-3`
- **Responsável:** Guilherme (Base de Dados)
- **Revisor:** Diogo
- **Descrição:** Passar do modelo de domínio para as tabelas, com chaves primárias e estrangeiras, cardinalidades e normalização até à 3FN.
- **Checklist:**
  - [ ] Tabelas, colunas e tipos (Postgres)
  - [ ] Chaves primárias e estrangeiras, e restrições (`unique`, `check`, `not null`)
  - [ ] Relações N:N resolvidas com tabelas intermédias (ex.: livro ↔ autor)
  - [ ] Ligação de `perfis` a `auth.users` (como no LAB04)
  - [ ] Justificar a normalização
  - [ ] `docs/base_de_dados/modelo_relacional.drawio` + `.png`
- **Critério de conclusão:** modelo aprovado e coerente com o modelo de domínio.
- **Depende de:** CARD 04

---

### CARD 18 — Criar o projeto Supabase e as tabelas (migrações SQL)

- **Tipo:** `base-de-dados` `fase-3`
- **Responsável:** Guilherme (Base de Dados)
- **Revisor:** Daniane
- **Descrição:** Criar o projeto Supabase do grupo. **Todo o SQL fica no repositório** (o enunciado exige que a estrutura da base de dados esteja no Git), e nunca só no painel.
- **Checklist:**
  - [ ] Criar o projeto Supabase e convidar os 4 elementos
  - [ ] Pasta `supabase/migrations/` com os scripts SQL numerados (`0001_tabelas.sql`, ...)
  - [ ] Índices nas colunas de pesquisa (título, autor, ISBN, nome/email/telemóvel do leitor)
  - [ ] Restrição que impeça dois empréstimos ativos do mesmo exemplar
  - [ ] **Ativar a RLS em todas as tabelas logo na criação** (as políticas vêm no CARD 19)
  - [ ] `.env.example` no repositório e `.env` real **fora** do Git
- **Critério de conclusão:** correr as migrações num projeto vazio recria a base de dados completa.
- **Depende de:** CARD 17

---

### CARD 19 — Papéis e políticas RLS (RGPD)

- **Tipo:** `segurança` `base-de-dados` `fase-3`
- **Responsável:** Diogo (Segurança)
- **Revisor:** Guilherme
- **Descrição:** Garantir no servidor (e não só a esconder botões na app, como explica o LAB05) que o catálogo é público e que os dados, a foto e o histórico de cada leitor só são vistos pelo próprio e pelos bibliotecários.
- **Checklist:**
  - [ ] Definir como se distingue Leitor de Bibliotecário (ex.: coluna `papel` no perfil + função `is_bibliotecario()`)
  - [ ] Políticas por tabela: catálogo (leitura pública, escrita só bibliotecário); perfis, empréstimos, multas e reservas (próprio + bibliotecário); avaliações (leitura pública, escrita do próprio)
  - [ ] Impedir que um leitor mude o próprio papel
  - [ ] Ficheiro `supabase/migrations/00xx_rls.sql`
  - [ ] Tabela de testes das regras (como na Parte 5 do LAB05): cada linha diz utilizador, ação e resultado esperado
  - [ ] Documentar em `docs/seguranca/rls.md`
- **Critério de conclusão:** todos os testes da tabela passam com 2 leitores e 1 bibliotecário.
- **Depende de:** CARD 18

---

### CARD 20 — Supabase Storage (buckets e políticas)

- **Tipo:** `segurança` `base-de-dados` `fase-3`
- **Responsável:** Diogo (Segurança)
- **Revisor:** Daniane
- **Descrição:** Buckets para as imagens. Este ponto vale 5% da nota.
- **Checklist:**
  - [ ] Bucket `capas` (público: o catálogo é público)
  - [ ] Bucket `fotos-leitores` (privado: só o próprio e os bibliotecários)
  - [ ] Bucket `danos` (privado: só bibliotecários)
  - [ ] Políticas de upload/leitura/remoção por bucket, em SQL no repositório
  - [ ] Limite de tamanho e tipos permitidos (jpg/png/webp) por causa dos poucos dados móveis
- **Critério de conclusão:** cada bucket recusa os acessos indevidos (testado).
- **Depende de:** CARD 19

---

### CARD 21 — Importar os dados iniciais

- **Tipo:** `base-de-dados` `fase-3`
- **Responsável:** Guilherme (Base de Dados)
- **Revisor:** Diogo
- **Descrição:** Os professores fornecem os dados iniciais (credenciais dos bibliotecários, géneros, autores, livros, exemplares, leitores e empréstimos). Este card não pertence a nenhum WP.
- **Checklist:**
  - [ ] Receber os dados dos professores
  - [ ] Script `supabase/seed.sql` (ou script de importação) no repositório
  - [ ] Confirmar que os dados respeitam as restrições e a RLS
- **Critério de conclusão:** base de dados com os dados iniciais e login dos bibliotecários a funcionar.
- **Depende de:** CARD 18

---

## FASE 4 — Esqueleto da app Flutter

### CARD 22 — Criar o projeto Flutter com Clean Architecture

- **Tipo:** `frontend` `fase-4`
- **Responsável:** Daniane (Team Leader)
- **Revisor:** Daniel
- **Descrição:** Base comum para todos trabalharem nos seus WP, igual à dos labs do prof. Carlos (LAB01–LAB05).
- **Checklist:**
  - [ ] `flutter create` na pasta `app/` do repositório
  - [ ] Dependências: `flutter_bloc`, `bloc`, `equatable`, `get_it`, `supabase_flutter`, `flutter_dotenv`, `image_picker`; dev: `bloc_test`, `mocktail`
  - [ ] Estrutura `lib/core/` (di, error, theme, router) e `lib/features/<feature>/{domain,data,presentation}`
  - [ ] `injection_container.dart` com `get_it`
  - [ ] `Supabase.initialize` com `.env`
  - [ ] `AppBlocObserver`
  - [ ] `analysis_options.yaml` com regras de lint
- **Critério de conclusão:** a app corre em Android e liga ao Supabase do grupo.
- **Depende de:** CARD 18

---

### CARD 23 — Autenticação e navegação por papel

- **Tipo:** `frontend` `segurança` `fase-4`
- **Responsável:** Daniane (Team Leader), com Diogo (Segurança)
- **Revisor:** Diogo
- **Descrição:** Feature `auth` (como no LAB04): registo de leitor, login, logout e um `AuthGate` que mostra menus diferentes ao Leitor e ao Bibliotecário.
- **Checklist:**
  - [ ] Domain / Data / Presentation (`AuthBloc`)
  - [ ] Registo cria o perfil de leitor
  - [ ] Navegação e menus conforme o papel
  - [ ] Testes: use cases, repository e `AuthBloc` (`blocTest`)
- **Critério de conclusão:** leitor e bibliotecário entram e veem menus diferentes; testes a passar.
- **Depende de:** CARD 22, CARD 19

---

### CARD 24 — Tema acessível e componentes partilhados

- **Tipo:** `frontend` `design` `fase-4`
- **Responsável:** Daniel (Design)
- **Revisor:** Daniane
- **Descrição:** Pôr o guia visual (CARD 15) em código, para todos os WP usarem os mesmos componentes.
- **Checklist:**
  - [ ] `ThemeData` claro/escuro em `lib/core/theme/`
  - [ ] Widgets partilhados em `lib/core/widgets/` (botões, campos, cartão de livro, estados de erro/vazio/carregamento)
  - [ ] Imagens com cache e tamanho reduzido (poucos dados móveis)
  - [ ] Testes de widget dos componentes
- **Critério de conclusão:** componentes usados nos ecrãs de autenticação.
- **Depende de:** CARD 22, CARD 15

---

### CARD 25 — Testes automáticos e integração contínua

- **Tipo:** `testes` `setup` `fase-4`
- **Responsável:** Daniane (Team Leader)
- **Revisor:** Guilherme
- **Descrição:** Os testes são feitos **ao longo do projeto**: uma US só está concluída com testes. Este card prepara a medição da cobertura (mínimo 60%) e uma verificação automática em cada Pull Request.
- **Checklist:**
  - [ ] `flutter test --coverage` a gerar `coverage/lcov.info`
  - [ ] Script para ver a percentagem de cobertura
  - [ ] GitHub Actions: `flutter analyze` + `flutter test --coverage` em cada PR
  - [ ] Documentar em `docs/testes/estrategia_testes.md` (o que se testa em cada camada, como no LAB03)
- **Critério de conclusão:** os PR mostram ✅/❌ dos testes; a cobertura é visível.
- **Depende de:** CARD 22

---

## FASE 5 — Desenvolvimento por Work Package

> **Regra para todos os cards desta fase.** O enunciado (secção 7) exige, para **cada US**:
> 1. **Design:** justificação das decisões; **diagrama de sequência** (`.drawio` + `.png`) quando a US envolve mais do que a app e a base de dados (Edge Function, API externa, Storage, FCM); rastreabilidade para o RF da Parte 1.
> 2. **Implementação:** cumpre o RF e os RNF da Parte 1.
> 3. **Testes:** automáticos, na app e no servidor quando aplicável.
> 4. **Demonstração:** a funcionar num dispositivo/emulador ligado ao Supabase do grupo.
>
> Cada card de US tem por isso a mesma checklist base:
> - [ ] `docs/parte2/USxx.md` com as decisões, a ligação ao RF e o diagrama de sequência (se aplicável)
> - [ ] Domain (entidade, repository, use case) · Data (data source, model, repository impl) · Presentation (bloc/cubit, ecrã)
> - [ ] Testes: use case, repository, bloc (`blocTest`) e servidor (se aplicável)
> - [ ] Demonstração gravada ou verificada pelo revisor
>
> Abaixo indica-se só o que é específico de cada US.

### WP#1 — Leitores · Responsável: **Diogo** · Revisor: **Daniel**

| Card | Título | Específico desta US | Diagrama de sequência |
|---|---|---|---|
| CARD 26 | US1 — Consultar e atualizar dados pessoais, foto e interesses | Upload da foto para o bucket `fotos-leitores`; compressão da imagem | Sim (Storage) |
| CARD 27 | US2 — Bibliotecário consulta leitor pelo número | Só bibliotecário (RLS) | Não |
| CARD 28 | US3 — Bibliotecário pesquisa leitores por nome, telemóvel ou email | Pesquisa paginada | Não |
| CARD 29 | US4 — Sugestões de livros por interesses | Regra das sugestões (função SQL ou Edge Function) | Sim, se for no servidor |
| CARD 30 | US5 — Eliminar a minha conta | RGPD: apagar/anonimizar dados, foto e histórico; regras de empréstimos/multas pendentes; apagar `auth.users` (Edge Function) | Sim |

### WP#2 — Livros e exemplares · Responsável: **Daniane** · Revisor: **Guilherme**

| Card | Título | Específico desta US | Diagrama de sequência |
|---|---|---|---|
| CARD 31 | US6 — Registar livro (ISBN válido e único) | Validação do dígito de controlo ISBN-10/13 (teste unitário); `unique` na BD | Não |
| CARD 32 | US7 — Preencher dados por ISBN a partir de várias fontes | Edge Function que consulta Google Books + Open Library, mostra o valor de cada fonte por campo para o bibliotecário escolher e guarda a fonte de cada campo; arquitetura extensível (interface `FonteBibliografica`) para novas fontes; testes com respostas simuladas | **Sim** |
| CARD 33 | US8 — Atualizar livro, incluindo a capa | Upload para o bucket `capas` | Sim (Storage) |
| CARD 34 | US9 — Registar exemplares e retirar de circulação | Código gerado automaticamente e estado de conservação; ao voltar a circulação, passa ao 1.º da lista de espera | Não |
| CARD 35 | US10 — Detalhe de um livro por ISBN | Exemplares disponíveis; ligação à média de avaliações (WP#4) | Não |
| CARD 36 | US11 — Pesquisar livros por género, título ou autor | Pesquisa paginada; imagens leves | Não |

### WP#3 — Empréstimos e reservas · Responsável: **Guilherme** · Revisor: **Daniane**

| Card | Título | Específico desta US | Diagrama de sequência |
|---|---|---|---|
| CARD 37 | US12 — Requisitar livro | Função no servidor **atómica** (transação/bloqueio) que valida exemplar disponível, sem atrasos, sem multas, máx. 3 livros, e calcula a data de devolução; teste de dois pedidos em simultâneo | **Sim** |
| CARD 38 | US13 — Devolver livro com multa por atraso | Multa de 0,15 €/dia **no servidor**, atualizada todos os dias por tarefa agendada (pg_cron); na devolução, passa ao 1.º da lista de espera; testes dos limites (no dia, 1 dia de atraso, fim de semana) | **Sim** |
| CARD 39 | US14 — Registar dano com fotografias | Upload de várias fotos para o bucket `danos`; exemplar sai de circulação | Sim (Storage) |
| CARD 40 | US15 — Empréstimos ativos, histórico e prolongar | Prolongamento validado no servidor (sem atraso, sem reservas) | Sim |
| CARD 41 | US16 — Reservar livro e entrar na lista de espera | Ordem da fila garantida no servidor; leitor com multas não reserva; máx. 3 reservas | Sim |
| CARD 42 | US17 — Consultar e cancelar reservas com posição na fila | Recalcular as posições ao cancelar | Não |

### WP#4 — Avaliações · Responsável: **Daniel** · Revisor: **Diogo**

| Card | Título | Específico desta US | Diagrama de sequência |
|---|---|---|---|
| CARD 43 | US18 — Avaliar livro (1–5 ★ + comentário) | Só quem tem ou teve o livro emprestado (validado no servidor); sem filtro automático | Sim |
| CARD 44 | US19 — Alterar ou eliminar a minha avaliação | Só o autor (RLS) | Não |
| CARD 45 | US20 — Média, nº de avaliações e comentários ordenados | Ordenar por mais recentes / mais úteis; paginação | Não |
| CARD 46 | US21 — Marcar avaliação como útil | Uma marcação por leitor; não pode marcar a própria | Não |
| CARD 47 | US22 — Top 5 por período e género | Consulta/vista SQL agregada | Não |
| CARD 48 | Denunciar e moderar comentários | Vem do enunciado (sem US numerada): leitor denuncia; bibliotecário mantém ou remove | Não |

---

## FASE 6 — WP#5 Notificações (bónus, opcional)

> Só avança se o grupo decidir fazer o bónus (CARD 10). Responsável: **Todos** · Revisor: **Daniane**

| Card | Título | Específico |
|---|---|---|
| CARD 49 | Configurar o Firebase Cloud Messaging | Projeto Firebase; Android/iOS; guardar o token do dispositivo no Supabase |
| CARD 50 | US23 — Notificações com a app fechada e abertura do ecrã certo | Deep link a partir da notificação; diagrama de sequência |
| CARD 51 | US24 — Escolher os tipos de notificação | Preferências por leitor |
| CARD 52 | US25 — Notificar empréstimo e devolução (com multa) | Edge Function chamada após o empréstimo/devolução |
| CARD 53 | US26 — Lembrete 1 dia antes e aviso no 1º dia de atraso | Tarefa agendada (cron) no Supabase |
| CARD 54 | US27 — Aviso de que a reserva passou a empréstimo | Gatilho quando a reserva passa a empréstimo (sem aviso de 12 h: não há levantamento) |

---

## FASE 7 — Integração e qualidade

### CARD 55 — Integração e testes em dispositivos reais

- **Tipo:** `testes` `fase-7`
- **Responsável:** Todos
- **Revisor:** Daniane
- **Checklist:**
  - [ ] Percurso completo: registar livro → requisitar → devolver com atraso → avaliar → Top 5
  - [ ] Testar em Android, iPhone (se houver) e tablet
  - [ ] Testar com rede fraca/sem rede e com letra do sistema aumentada
  - [ ] Registar os defeitos encontrados como issues com a label `bug`
- **Depende de:** CARDs 26–48

---

### CARD 56 — Verificar cobertura ≥ 60% e RNF

- **Tipo:** `testes` `revisão` `fase-7`
- **Responsável:** Daniane (Team Leader)
- **Revisor:** Guilherme
- **Checklist:**
  - [ ] Cobertura total da app ≥ 60% (ideal: margem acima de 70%)
  - [ ] Cada RNF da Parte 1 verificado e com evidência (print, teste ou medição)
  - [ ] Matriz de rastreabilidade atualizada com os cards da Parte 2
- **Depende de:** CARD 55

---

### CARD 60 — Cópias locais para consulta sem rede

- **Tipo:** `frontend` `fase-7`
- **Responsável:** Daniane (base em `core/` e WP#2); cada WP guarda os seus dados
- **Revisor:** Guilherme
- **Origem:** resposta do docente ao documento M5 (CL-82, CL-83); RNF-R06, AD7
- **Descrição:** sem rede, a app mostra a última versão guardada do que é relevante, em modo de leitura, com a hora da última atualização. Não há escritas locais nem sincronização posterior.
- **Checklist:**
  - [ ] Base de dados local (`sqflite`) em `core/` e serviço de ligação à rede
  - [ ] WP#2: última pesquisa do catálogo e detalhes de livros abertos
  - [ ] WP#3: os meus empréstimos e as minhas reservas
  - [ ] Sem rede: mensagem com a hora da última atualização; as ações que alteram dados ficam bloqueadas com uma mensagem clara
  - [ ] Testes do datasource local e do repositório (com rede / sem rede)
- **Depende de:** CARDs 31–36 (WP#2) e 37–42 (WP#3)

---

### CARD 61 — Supabase Realtime (1 ou 2 tabelas)

- **Tipo:** `backend` `frontend` `fase-7`
- **Responsável:** Daniane (disponibilidade dos livros, no card 35) e Guilherme (reservas, WP#3)
- **Revisor:** Guilherme
- **Origem:** resposta do docente ao documento M5 (CL-85); RNF-I04, AD8
- **Checklist:**
  - [x] `disponibilidade_livros` publicada no Realtime (migração `0009`); o detalhe do livro atualiza o nº de disponíveis sozinho
  - [ ] `reservas` publicada no Realtime (WP#3, Guilherme); o leitor vê a posição na fila e o aviso de livro disponível sem recarregar
  - [ ] Demonstração com 2 telemóveis: emprestar num, ver o nº mudar no outro
- **Depende de:** CARD 35

---

## FASE 8 — Documentação final, apresentação e defesa (40% da nota)

### CARD 57 — Documentação da Parte 2 no repositório

- **Tipo:** `documentação` `fase-8`
- **Responsável:** Cada um no seu WP; a Daniane junta
- **Revisor:** Todos
- **Checklist:**
  - [ ] `docs/parte2/USxx.md` de todas as US completos
  - [ ] `docs/arquitetura.md` com a Clean Architecture, os Bloc/Cubit e as justificações
  - [ ] `README.md` com instruções para correr a app, as migrações e os testes
  - [ ] Tag Git `parte2-entrega`
- **Depende de:** CARD 56

---

### CARD 58 — Preparar a apresentação e a demonstração

- **Tipo:** `apresentação` `fase-8`
- **Responsável:** Daniane (Team Leader); cada um prepara o seu WP
- **Revisor:** Todos
- **Checklist:**
  - [ ] Slides: problema, arquitetura, um bloco por WP, testes/cobertura
  - [ ] Guião da demo por WP (contas de teste preparadas)
  - [ ] Plano B: vídeo da demo caso o dispositivo falhe
- **Depende de:** CARD 57

---

### CARD 59 — Ensaio da defesa

- **Tipo:** `apresentação` `fase-8`
- **Responsável:** Todos
- **Revisor:** —
- **Descrição:** A avaliação é individual: cada um tem de saber explicar o seu WP (decisões, código, testes e diagramas de sequência) e responder a perguntas sobre os WP dos colegas.
- **Checklist:**
  - [ ] Lista de perguntas prováveis e respostas (ex.: "como evitaram o duplo empréstimo?", "porque Bloc e não Cubit aqui?", "como garantem o RGPD?")
  - [ ] Pelo menos 1 ensaio completo com tempo
- **Depende de:** CARD 58
