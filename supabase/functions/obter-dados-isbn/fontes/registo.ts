import { FonteBibliografica } from "./fonte_bibliografica.ts";
import { GoogleBooks } from "./google_books.ts";
import { OpenLibrary } from "./open_library.ts";

/** Todas as fontes que a função sabe consultar. Uma fonte nova junta-se aqui. */
export function todasAsFontes(): FonteBibliografica[] {
  return [new GoogleBooks(Deno.env.get("GOOGLE_BOOKS_API_KEY")), new OpenLibrary()];
}
