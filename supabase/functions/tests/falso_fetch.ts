/** fetch falso para os testes: responde conforme o início do URL, sem ir à internet. */
export function fetchFalso(respostas: Record<string, unknown>, status = 200): typeof fetch {
  return ((entrada: string | URL | Request) => {
    const url = entrada.toString();
    const prefixo = Object.keys(respostas).find((p) => url.startsWith(p));
    if (!prefixo) return Promise.resolve(new Response("{}", { status: 404 }));
    return Promise.resolve(new Response(JSON.stringify(respostas[prefixo]), { status }));
  }) as typeof fetch;
}

export const sinal = new AbortController().signal;
