import { DadosFonte, FonteBibliografica, limpar } from "./fonte_bibliografica.ts";

/** Google Books API (RNF-IF01). A chave é opcional e fica nos segredos da função. */
export class GoogleBooks implements FonteBibliografica {
  readonly nome = "Google Books";

  constructor(
    private readonly chave?: string,
    private readonly fetcher: typeof fetch = fetch,
  ) {}

  async obter(isbn: string, signal: AbortSignal): Promise<DadosFonte | null> {
    const url = new URL("https://www.googleapis.com/books/v1/volumes");
    url.searchParams.set("q", `isbn:${isbn}`);
    if (this.chave) url.searchParams.set("key", this.chave);

    const resposta = await this.fetcher(url, { signal });
    if (!resposta.ok) throw new Error(`Google Books respondeu ${resposta.status}`);

    const json = await resposta.json();
    const info = json?.items?.[0]?.volumeInfo;
    if (!info) return null;

    const imagens = info.imageLinks ?? {};
    const capa = imagens.thumbnail ?? imagens.smallThumbnail;

    return {
      titulo: limpar(info.title),
      autores: Array.isArray(info.authors)
        ? info.authors.map(limpar).filter((a: string | undefined): a is string => !!a)
        : undefined,
      descricao: limpar(info.description),
      capa: typeof capa === "string" ? capa.replace(/^http:/, "https:") : undefined,
    };
  }
}
