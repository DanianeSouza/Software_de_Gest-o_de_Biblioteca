# 📚 Software de Gestão de Biblioteca

Aplicação móvel multiplataforma para a gestão de uma Biblioteca Municipal: coleção bibliográfica, leitores, empréstimos, reservas e avaliações.

**Stack:** Flutter · Bloc/Cubit · Supabase (Postgres, Auth, Storage, Edge Functions) · Firebase Cloud Messaging (bónus)

---

## 👥 Equipa

| Elemento | Nº | Papel | Work Package |
|---|---|---|---|
| Daniane Souza | 2025055 | Team Leader | WP#2 — Livros e exemplares |
| Daniel Souza | 2025057 | Design | WP#4 — Avaliações |
| Diogo Santos | 2025001 | Segurança | WP#1 — Leitores |
| Guilherme Gomes | 2025132 | Base de Dados | WP#3 — Empréstimos e reservas |

**Grupo:** 1
**Instituição:** ISTEC — Instituto Superior de Tecnologias Avançadas do Porto
**Curso:** Desenvolvimento de Software — 2º ano
**Unidade Curricular:** Computação Móvel — 2026/2027
**Docente:** Carlos Alves

---

## 🗂️ Documentação

### Planeamento
- [Backlog e cards do projeto](docs/BACKLOG.md)
- [Regras de trabalho em Git](CONTRIBUTING.md)
- [Enunciado](docs/enunciado/)

### 📄 Documento de entrega
**[Especificação de Requisitos de Software (SRS)](docs/SRS.md)**: reúne toda a análise no template do docente (atores, casos de uso no formato de Larman, modelo de domínio, interfaces, modelo relacional, FURPS+, arquitetura e uso de IA). É este o documento a apresentar ao professor.

### Parte 1 — Análise de requisitos
| # | Artefacto | Estado |
|---|---|---|
| — | [User stories](docs/parte1/00_user_stories/user_stories.md) (27 do enunciado + 6 derivadas) | 🔍 v1 em revisão |
| 1 | [Modelo conceptual de domínio](docs/parte1/01_modelo_dominio/README.md) | 🔍 v1 em revisão |
| 2 | [Diagrama de casos de uso](docs/parte1/02_casos_de_uso/README.md) e [descrições dos casos de uso](docs/SRS.md#3-casos-de-uso-e-funcionalidades-do-sistema) | 🔍 v1 em revisão |
| 3 | [Requisitos funcionais](docs/parte1/03_requisitos_funcionais/README.md) (RF-01 a RF-32) | 🔍 v1 em revisão |
| 4 | [Requisitos não funcionais (FURPS+)](docs/SRS.md#7-atributos-de-qualidade-furps) (47 RNF) | 🔍 v1 em revisão |
| — | [Clarificações com o cliente](docs/parte1/05_clarificacoes_cliente/clarificacoes.md) | ❓ por enviar |
| — | [Análise das regras de negócio em falta](docs/parte1/05_clarificacoes_cliente/analise_regras_em_falta.md) | 🔍 v1 em revisão |
| — | [Matriz de rastreabilidade](docs/parte1/rastreabilidade.md) | 🔍 v1 em revisão |

### Diagramas (draw.io)
| Diagrama | Onde |
|---|---|
| Modelo conceptual de domínio (UML) | [docs/parte1/01_modelo_dominio](docs/parte1/01_modelo_dominio/README.md) |
| Diagrama de casos de uso | [docs/parte1/02_casos_de_uso](docs/parte1/02_casos_de_uso/README.md) |
| Modelo relacional de dados | [docs/base_de_dados](docs/base_de_dados/README.md) |
| Diagramas de sequência (US6/7, US12, US13/14) | [docs/parte2](docs/parte2/README.md) |

### Parte 2 — Desenvolvimento
- [Design de UI/UX](docs/design/README.md)
- [Base de dados](docs/base_de_dados/README.md)
- [Segurança (RLS, Storage, RGPD)](docs/seguranca/README.md)
- [Estratégia de testes](docs/testes/README.md)
- [Documentação por User Story](docs/parte2/README.md)

> Legenda: ⏳ Em curso · 🔍 Em revisão · ✅ Concluído

---

## 📁 Estrutura do repositório

```
├── README.md               ← este índice
├── CONTRIBUTING.md         ← regras de branches, commits e Pull Requests
├── docs/                   ← toda a documentação do projeto
│   ├── BACKLOG.md
│   ├── enunciado/
│   ├── parte1/             ← análise de requisitos (1ª entrega)
│   ├── design/             ← guia visual e wireframes
│   ├── base_de_dados/      ← modelo relacional
│   ├── seguranca/          ← RLS, Storage, RGPD
│   ├── testes/             ← estratégia e cobertura
│   └── parte2/             ← decisões e diagramas de sequência por US
├── app/                    ← projeto Flutter (a criar na Fase 4)
└── supabase/               ← migrações SQL e Edge Functions (a criar na Fase 3)
```

Os diagramas são feitos em **[draw.io](https://app.diagrams.net/)** e guardados em dois formatos: `.drawio` (editável) e `.png` (para se verem diretamente no GitHub).
