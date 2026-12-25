// Edge Function obter-dados-isbn (US7, RF-07, UC11).
//
// Recebe { "isbn": "<ISBN-13>" } e devolve, campo a campo, o valor de cada
// fonte bibliográfica ativa. Só aceita pedidos de um bibliotecário com sessão iniciada.
import { createClient } from "jsr:@supabase/supabase-js@2";

import { ClienteAcesso, verificarBibliotecario } from "./acesso.ts";
import { combinar } from "./combinar.ts";
import { FonteBibliografica } from "./fontes/fonte_bibliografica.ts";
import { todasAsFontes } from "./fontes/registo.ts";

const cabecalhos = {
  "Content-Type": "application/json",
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function responder(corpo: unknown, status = 200) {
  return new Response(JSON.stringify(corpo), { status, headers: cabecalhos });
}

// A chave service_role só existe no servidor (RNF-F06): aqui só confirma quem pede
// e lê a configuração das fontes.
const admin = createClient(
  Deno.env.get("SUPABASE_URL")!,
  Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
);

/** As fontes marcadas como ativas na tabela `fontes_bibliograficas`, por prioridade. */
async function fontesAtivas(): Promise<FonteBibliografica[]> {
  const { data, error } = await admin
    .from("fontes_bibliograficas")
    .select("nome")
    .eq("ativa", true)
    .order("prioridade");
  if (error) throw error;

  const conhecidas = todasAsFontes();
  return data
    .map((linha) => conhecidas.find((f) => f.nome === linha.nome))
    .filter((f): f is FonteBibliografica => f !== undefined);
}

Deno.serve(async (pedido) => {
  if (pedido.method === "OPTIONS") return new Response(null, { headers: cabecalhos });
  if (pedido.method !== "POST") return responder({ erro: "Use POST." }, 405);

  const acesso = await verificarBibliotecario(pedido, admin as unknown as ClienteAcesso);
  if (!acesso.permitido) return responder({ erro: acesso.erro }, acesso.status);

  let isbn: unknown;
  try {
    ({ isbn } = await pedido.json());
  } catch {
    return responder({ erro: "Pedido inválido." }, 400);
  }
  // A app já converte para ISBN-13 (ValidarIsbn); aqui só se confirma o formato.
  if (typeof isbn !== "string" || !/^97[89]\d{10}$/.test(isbn)) {
    return responder({ erro: "ISBN inválido." }, 400);
  }

  try {
    return responder(await combinar(isbn, await fontesAtivas()));
  } catch (e) {
    console.error(e);
    return responder({ erro: "Não foi possível consultar as fontes." }, 500);
  }
});
