# Edge Functions

| Função | O que faz | Card |
|---|---|---|
| `obter-dados-isbn` | Recebe um ISBN-13 e devolve, campo a campo, o valor de cada fonte bibliográfica ativa (Google Books, Open Library) | 32 |

## obter-dados-isbn

**Pedido:** `POST` com a sessão de um **bibliotecário** (cabeçalho `Authorization: Bearer <token da sessão>`, que o `supabase_flutter` envia sozinho) e o corpo `{ "isbn": "9789720046710" }`.

**Acesso:** sem sessão, ou só com a chave pública da app, a resposta é `401`; com a sessão de um leitor, `403`. Assim ninguém gasta a quota do Google Books de fora da app.

**Resposta:**

```json
{
  "isbn": "9789720046710",
  "encontrado": true,
  "campos": {
    "titulo":    [{ "valor": "Ensaio sobre a Cegueira", "fontes": ["Google Books", "Open Library"] }],
    "autores":   [{ "valor": ["José Saramago"], "fontes": ["Google Books"] }],
    "descricao": [{ "valor": "…", "fontes": ["Open Library"] }],
    "capa":      [{ "valor": "https://…", "fontes": ["Open Library"] }]
  },
  "indisponiveis": [],
  "obtidoEm": "2026-12-25T14:00:00.000Z"
}
```

- As fontes são consultadas em paralelo, com 5 s de limite cada. Uma fonte que falha aparece em `indisponiveis`.
- Valores iguais aparecem uma só vez, com as fontes todas. A função não escolhe: o bibliotecário escolhe na app (RN-07.2).
- As fontes usadas são as linhas ativas da tabela `fontes_bibliograficas`, por `prioridade`.

**Acrescentar uma fonte nova (RNF-S04):** criar uma classe em `fontes/` que implementa `FonteBibliografica`, juntá-la em `fontes/registo.ts` e inserir uma linha com o mesmo `nome` em `fontes_bibliograficas`. A app não muda.

**Segredo opcional:** `GOOGLE_BOOKS_API_KEY`. Sem chave, o Google Books partilha uma quota pequena e pode responder 429, e aí aparece como indisponível.

## Testes

Com o [Deno](https://deno.com) instalado, dentro de `supabase/functions`:

```bash
deno test tests/
```

Os testes usam respostas simuladas e não vão à internet.
