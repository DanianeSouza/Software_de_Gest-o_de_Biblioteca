# Regras de trabalho no repositório

Estas regras servem para quatro pessoas trabalharem no mesmo repositório sem conflitos nem trabalho perdido.

## 1. Branches

- O `main` está **protegido**: ninguém faz push direto. Tudo entra por **Pull Request (PR)**.
- Cria-se um branch por card, a partir do `main` atualizado:

| Tipo de trabalho | Nome do branch | Exemplo |
|---|---|---|
| Documentação | `docs/<tema>` | `docs/modelo-dominio` |
| Base de dados | `db/<tema>` | `db/rls-emprestimos` |
| Funcionalidade | `feat/wp<n>-<tema>` | `feat/wp2-registo-isbn` |
| Correção | `fix/<tema>` | `fix/calculo-multa` |
| Testes | `test/<tema>` | `test/wp3-requisicao` |

```bash
git checkout main
git pull
git checkout -b docs/modelo-dominio
```

## 2. Commits

Mensagens curtas, no presente, com um prefixo:

| Prefixo | Uso | Exemplo |
|---|---|---|
| `docs:` | documentação e diagramas | `docs: adiciona modelo de domínio v1` |
| `feat:` | nova funcionalidade | `feat: requisição de livro com validação no servidor` |
| `fix:` | correção | `fix: multa contava o dia da devolução` |
| `test:` | testes | `test: blocTest do LoansBloc` |
| `db:` | SQL, migrações, políticas | `db: políticas RLS da tabela emprestimos` |
| `chore:` | configuração, dependências | `chore: adiciona get_it ao pubspec` |

## 3. Pull Requests

1. Título do PR igual ao título do card.
2. Na descrição, ligar ao card com `Closes #<nº da issue>`: o card fecha sozinho quando o PR entra no `main`.
3. **1 aprovação obrigatória**, do revisor indicado no card. Ninguém aprova o próprio PR.
4. Os testes automáticos têm de passar (a partir da Fase 4).
5. Depois do merge, apagar o branch.

## 4. Diagramas

- Ferramenta: **draw.io** ([app.diagrams.net](https://app.diagrams.net/) ou a extensão *Draw.io Integration* do VS Code).
- Guardar **sempre** os dois ficheiros, com o mesmo nome, na pasta do artefacto:
  - `nome.drawio` → ficheiro editável
  - `nome.png` → exportado (File → Export as → PNG, escala 200%, fundo branco)
- Sempre que se altera o `.drawio`, exporta-se de novo o `.png`.
- O `.png` aparece no `README.md` da pasta com `![Descrição](nome.png)`.
- Os diagramas seguem os slides *Requisitos e Modelação* e o template *Especificação de Requisitos* do Prof. Carlos Alves, sem cores (só preto e branco).

## 5. Segredos

- **Nunca** fazer commit do `.env` nem de chaves. O `.env` já está no `.gitignore`.
- Usa-se o `.env.example` (sem valores reais) para mostrar que variáveis são necessárias.
- A `service_role key` do Supabase **nunca** vai para a app nem para o repositório.

## 6. Board (GitHub Projects)

- `Backlog` → `A fazer` → `Em curso` → `Em revisão` → `Concluído`
- Quem começa um card move-o para **Em curso** e atribui-o a si.
- Ao abrir o PR, o card passa a **Em revisão**.
- Só o **revisor** move para **Concluído**, depois do merge.
