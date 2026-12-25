# Estratégia de testes

Os testes acompanham todo o projeto: **uma user story só está concluída quando tem testes** e o PR passa na verificação automática. Meta: **cobertura ≥ 60%** do código da app (RNF-S01).

## O que se testa em cada camada (como no LAB03)

| Camada | O que se testa | Ferramentas | Exemplo |
|---|---|---|---|
| **domain** — use cases | As regras que estão na app (validações) e que o use case chama o repositório certo | `test`, `mocktail` (repositório falso) | `Registar` recusa palavra-passe com menos de 8 caracteres |
| **data** — repositórios | Converte os dados do Supabase em entidades e as exceções em `Failure` com mensagem clara | `test`, `mocktail` (datasource falso) | `AuthRepositoryImpl` devolve "Email ou palavra-passe errados." |
| **presentation** — Blocs/Cubits | A sequência de estados para cada evento (sucesso e erro) | `bloc_test`, `mocktail` (use cases falsos) | `AuthBloc` emite `[AuthACarregar, AuthAutenticado]` |
| **presentation** — widgets | Os componentes partilhados mostram o texto certo, respondem ao toque e respeitam a acessibilidade (48 dp, letra a 200%) | `flutter_test` (`testWidgets`) | `BotaoPrincipal` chama a função ao ser premido |
| **servidor** — SQL | Políticas RLS e restrições (não fazem parte da cobertura da app) | `supabase/testes_rls.sql` | Um leitor não vê o perfil de outro |

Regras:

- Os testes **nunca** ligam ao Supabase real: o datasource ou o use case é substituído por um *mock*.
- A pasta `test/` tem a mesma estrutura que `lib/` (ex.: `lib/features/auth/domain/usecases/registar.dart` → `test/features/auth/domain/usecases/registar_test.dart`).
- Cada teste tem um nome que diz o que se espera, em português.

## Como correr

```bash
cd app
flutter test                 # todos os testes
flutter test --coverage      # gera coverage/lcov.info
```

Para ver no VS Code que linhas estão testadas: extensão **Coverage Gutters** → *Watch* (usa o `coverage/lcov.info`).

## Verificação automática (GitHub Actions)

Em cada PR para o `main` corre `.github/workflows/flutter.yml`: `flutter analyze` + `flutter test --coverage`. A percentagem de cobertura aparece no resumo da execução (separador **Actions** → a execução → *Summary*). O `main` só aceita PR com a verificação **testes** a verde.
