import { assertEquals } from "jsr:@std/assert@1";

import { ClienteAcesso, verificarBibliotecario } from "../obter-dados-isbn/acesso.ts";

/** Cliente simulado: tokens conhecidos → utilizador; utilizador → papel. */
function cliente(
  utilizadores: Record<string, string>,
  papeis: Record<string, string>,
): ClienteAcesso {
  return {
    auth: {
      getUser: (jwt) =>
        Promise.resolve(
          utilizadores[jwt]
            ? { data: { user: { id: utilizadores[jwt] } }, error: null }
            : { data: { user: null }, error: new Error("invalid JWT") },
        ),
    },
    from: () => ({
      select: () => ({
        eq: (_coluna, id) => ({
          maybeSingle: () =>
            Promise.resolve({ data: papeis[id] ? { papel: papeis[id] } : null, error: null }),
        }),
      }),
    }),
  };
}

const c = cliente({ "token-biblio": "u1", "token-leitor": "u2" }, {
  u1: "bibliotecario",
  u2: "leitor",
});

function pedido(token?: string) {
  return new Request("http://local/obter-dados-isbn", {
    method: "POST",
    headers: token ? { Authorization: `Bearer ${token}` } : {},
  });
}

Deno.test("bibliotecário com sessão: permitido", async () => {
  assertEquals(await verificarBibliotecario(pedido("token-biblio"), c), { permitido: true });
});

Deno.test("leitor: 403", async () => {
  const r = await verificarBibliotecario(pedido("token-leitor"), c);
  assertEquals(r.permitido ? 0 : r.status, 403);
});

Deno.test("só a chave pública (sem utilizador): 401", async () => {
  const r = await verificarBibliotecario(pedido("chave-publica"), c);
  assertEquals(r.permitido ? 0 : r.status, 401);
});

Deno.test("sem Authorization: 401", async () => {
  const r = await verificarBibliotecario(pedido(), c);
  assertEquals(r.permitido ? 0 : r.status, 401);
});
