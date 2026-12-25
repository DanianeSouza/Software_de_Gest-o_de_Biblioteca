import { DadosFonte, FonteBibliografica, limpar } from "./fonte_bibliografica.ts";

/** Open Library (RNF-IF01). Não precisa de chave. */
export class OpenLibrary implements FonteBibliografica {
  readonly nome = "Open Library";

  constructor(private readonly fetcher: typeof fetch = fetch) {}

  async obter(isbn: string, signal: AbortSignal): Promise<DadosFonte | null> {
    const url = new URL("https://openlibrary.org/api/books");
    url.searchParams.set("bibkeys", `ISBN:${isbn}`);
    url.searchParams.set("format", "json");
    url.searchParams.set("jscmd", "data");

    const resposta = await this.fetcher(url, { signal });
    if (!resposta.ok) throw new Error(`Open Library respondeu ${resposta.status}`);

    const livro = (await resposta.json())?.[`ISBN:${isbn}`];
    if (!livro) return null;

    const capa = livro.cover?.large ?? livro.cover?.medium;

    return {
      titulo: limpar(livro.title),
      autores: Array.isArray(livro.authors)
        ? livro.authors.map((a: { name?: string }) => limpar(a?.name))
          .filter((a: string | undefined): a is string => !!a)
        : undefined,
      descricao: await this.obterDescricao(isbn, signal),
      capa: typeof capa === "string" ? capa.replace(/^http:/, "https:") : undefined,
    };
  }

  /** A descrição está na edição ou na obra; se falhar, o livro vem sem descrição. */
  private async obterDescricao(isbn: string, signal: AbortSignal): Promise<string | undefined> {
    try {
      const edicao = await this.lerJson(`https://openlibrary.org/isbn/${isbn}.json`, signal);
      const daEdicao = textoDe(edicao?.description);
      if (daEdicao) return daEdicao;

      const obra = edicao?.works?.[0]?.key;
      if (typeof obra !== "string" || !/^\/works\/OL\d+W$/.test(obra)) return undefined;
      return textoDe(
        (await this.lerJson(`https://openlibrary.org${obra}.json`, signal))?.description,
      );
    } catch {
      return undefined;
    }
  }

  private async lerJson(url: string, signal: AbortSignal) {
    const resposta = await this.fetcher(url, { signal });
    return resposta.ok ? await resposta.json() : null;
  }
}

/** A Open Library guarda a descrição como texto ou como `{ value: texto }`. */
function textoDe(descricao: unknown): string | undefined {
  if (typeof descricao === "object" && descricao !== null) {
    return limpar((descricao as { value?: unknown }).value);
  }
  return limpar(descricao);
}
