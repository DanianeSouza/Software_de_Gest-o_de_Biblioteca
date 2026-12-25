# App Flutter — Biblioteca

App única para Android, iOS e web (Flutter + Bloc/Cubit + Supabase), organizada em Clean Architecture:

```text
lib/
├── main.dart, app.dart
├── core/       di (get_it), error, theme, router, widgets partilhados
└── features/   auth · leitores · livros · emprestimos · avaliacoes · notificacoes
                └── domain / data / presentation
test/           a mesma estrutura de lib/
```

## Correr

1. Copiar `.env.example` para `.env` e preencher com o URL e a chave pública do Supabase do grupo (o `.env` não vai para o Git).
2. `flutter pub get`
3. `flutter run -d chrome` (web) ou `flutter run` (Android/iOS)

## Testes

`flutter test --coverage` — a estratégia de testes fica em `docs/testes/estrategia_testes.md` (card 25).
