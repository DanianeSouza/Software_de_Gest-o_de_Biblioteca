# Software de Gestão de Biblioteca

**Grupo:** 1
**Elementos:** Guilherme Gomes, Diogo Santos, Daniel Souza, Daniane Souza
**Unidade Curricular:** Computação Móvel
**Docente:** Carlos Alves

Aplicação móvel para a gestão de uma biblioteca municipal: catálogo de livros, leitores, empréstimos, reservas e avaliações.

**Tecnologias:** Flutter, Bloc/Cubit, Supabase (PostgreSQL, Auth, Storage e Edge Functions) e Firebase Cloud Messaging (bónus).

## Equipa

| Nº | Nome | Papel | Work package |
|---|---|---|---|
| 2025055 | Daniane Souza | Team Leader | WP#2 — Livros e exemplares |
| 2025057 | Daniel Souza | Design | WP#4 — Avaliações |
| 2025001 | Diogo Santos | Segurança | WP#1 — Leitores |
| 2025132 | Guilherme Gomes | Base de Dados | WP#3 — Empréstimos e reservas |
| — | Todos | — | WP#5 — Notificações (bónus) |

## Documento de entrega

- [Especificação de Requisitos de Software (SRS)](docs/SRS.md): reúne a análise da Parte 1 no template do docente.

## Parte 1 — Análise de requisitos

| Artefacto | Ficheiros |
|---|---|
| User stories | [user_stories.md](docs/parte1/00_user_stories/user_stories.md) |
| Modelo conceptual de domínio | [README](docs/parte1/01_modelo_dominio/README.md) · [imagem](docs/parte1/01_modelo_dominio/modelo_dominio.png) · [draw.io](docs/parte1/01_modelo_dominio/modelo_dominio.drawio) |
| Casos de uso | [README](docs/parte1/02_casos_de_uso/README.md) · [descrições](docs/parte1/02_casos_de_uso/descricoes_casos_de_uso.md) · [imagem](docs/parte1/02_casos_de_uso/casos_de_uso.png) · [draw.io](docs/parte1/02_casos_de_uso/casos_de_uso.drawio) |
| Requisitos funcionais | [README](docs/parte1/03_requisitos_funcionais/README.md) · [WP#1](docs/parte1/03_requisitos_funcionais/RF_WP1_leitores.md) · [WP#2](docs/parte1/03_requisitos_funcionais/RF_WP2_livros.md) · [WP#3](docs/parte1/03_requisitos_funcionais/RF_WP3_emprestimos.md) · [WP#4](docs/parte1/03_requisitos_funcionais/RF_WP4_avaliacoes.md) · [WP#5](docs/parte1/03_requisitos_funcionais/RF_WP5_notificacoes.md) |
| Requisitos não funcionais (FURPS+) | [RNF_FURPS.md](docs/parte1/04_requisitos_nao_funcionais/RNF_FURPS.md) |
| Clarificações com o cliente | [clarificacoes.md](docs/parte1/05_clarificacoes_cliente/clarificacoes.md) · [análise das regras em falta](docs/parte1/05_clarificacoes_cliente/analise_regras_em_falta.md) |
| Rastreabilidade | [rastreabilidade.md](docs/parte1/rastreabilidade.md) |
| Modelo relacional | [README](docs/base_de_dados/README.md) · [imagem](docs/base_de_dados/modelo_relacional.png) · [draw.io](docs/base_de_dados/modelo_relacional.drawio) |

## Parte 2 — Desenvolvimento

- [Diagramas de sequência](docs/parte2/diagramas_sequencia/): registar livro (US6/US7), requisitar livro (US12) e devolver livro (US13/US14)
- [Design](docs/design/README.md) · [Segurança](docs/seguranca/README.md) · [Testes](docs/testes/README.md)
- [Aplicação Flutter](app/README.md) · [Supabase](supabase/README.md)

## Organização

- [Enunciado](docs/enunciado/)
- [Backlog](docs/BACKLOG.md)
- [Regras de trabalho em Git](CONTRIBUTING.md)

```
├── README.md
├── CONTRIBUTING.md
├── app/            aplicação Flutter (Parte 2)
├── supabase/       migrações e Edge Functions (Parte 2)
└── docs/
    ├── SRS.md      documento de entrega
    ├── enunciado/
    ├── parte1/     análise de requisitos
    ├── parte2/     diagramas de sequência e documentação por US
    ├── base_de_dados/
    ├── design/
    ├── seguranca/
    └── testes/
```
