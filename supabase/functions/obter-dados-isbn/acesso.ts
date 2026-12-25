/**
 * Só um bibliotecário com sessão iniciada pode consultar as fontes (RN-06.6).
 * Assim a chave pública da app não chega para gastar a quota do Google Books.
 */

/** O mínimo do cliente Supabase que esta verificação usa (facilita os testes). */
export interface ClienteAcesso {
  auth: {
    getUser(jwt: string): Promise<{ data: { user: { id: string } | null }; error: unknown }>;
  };
  from(tabela: string): {
    select(colunas: string): {
      eq(coluna: string, valor: string): {
        maybeSingle(): Promise<{ data: { papel: string } | null; error: unknown }>;
      };
    };
  };
}

export type Acesso = { permitido: true } | { permitido: false; status: 401 | 403; erro: string };

export async function verificarBibliotecario(
  pedido: Request,
  cliente: ClienteAcesso,
): Promise<Acesso> {
  const jwt = pedido.headers.get("Authorization")?.replace(/^Bearer\s+/i, "");
  if (!jwt) return { permitido: false, status: 401, erro: "Inicie sessão." };

  const { data, error } = await cliente.auth.getUser(jwt);
  if (error || !data.user) return { permitido: false, status: 401, erro: "Inicie sessão." };

  const perfil = await cliente.from("perfis").select("papel").eq("id", data.user.id).maybeSingle();
  if (perfil.data?.papel !== "bibliotecario") {
    return { permitido: false, status: 403, erro: "Só um bibliotecário pode consultar as fontes." };
  }
  return { permitido: true };
}
