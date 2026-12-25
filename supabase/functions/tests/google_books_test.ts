import { assertEquals, assertRejects } from "jsr:@std/assert@1";

import { GoogleBooks } from "../obter-dados-isbn/fontes/google_books.ts";
import { fetchFalso, sinal } from "./falso_fetch.ts";

const URL_GB = "https://www.googleapis.com/books/v1/volumes";

Deno.test("Google Books: lê título, autores, descrição e capa em https", async () => {
  const fonte = new GoogleBooks(
    undefined,
    fetchFalso({
      [URL_GB]: {
        totalItems: 1,
        items: [{
          volumeInfo: {
            title: "Ensaio sobre a Cegueira",
            authors: ["José Saramago"],
            description: "<p>Uma   cegueira branca.</p>",
            imageLinks: { thumbnail: "http://books.google.com/capa.jpg" },
          },
        }],
      },
    }),
  );

  assertEquals(await fonte.obter("9789720046710", sinal), {
    titulo: "Ensaio sobre a Cegueira",
    autores: ["José Saramago"],
    descricao: "Uma cegueira branca.",
    capa: "https://books.google.com/capa.jpg",
  });
});

Deno.test("Google Books: ISBN desconhecido devolve null", async () => {
  const fonte = new GoogleBooks(undefined, fetchFalso({ [URL_GB]: { totalItems: 0 } }));
  assertEquals(await fonte.obter("9789720046710", sinal), null);
});

Deno.test("Google Books: erro do servidor lança erro", async () => {
  const fonte = new GoogleBooks(undefined, fetchFalso({ [URL_GB]: {} }, 503));
  await assertRejects(() => fonte.obter("9789720046710", sinal));
});
