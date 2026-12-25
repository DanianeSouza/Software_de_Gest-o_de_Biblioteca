import { assertEquals } from "jsr:@std/assert@1";

import { OpenLibrary } from "../obter-dados-isbn/fontes/open_library.ts";
import { fetchFalso, sinal } from "./falso_fetch.ts";

const ISBN = "9780306406157";
const URL_DADOS = "https://openlibrary.org/api/books";

Deno.test("Open Library: lê os dados e a descrição da obra", async () => {
  const fonte = new OpenLibrary(fetchFalso({
    [URL_DADOS]: {
      [`ISBN:${ISBN}`]: {
        title: "Livro de Teste",
        authors: [{ name: "Ana Autora" }, { name: "Rui Autor" }],
        cover: {
          medium: "https://covers.openlibrary.org/m.jpg",
          large: "https://covers.openlibrary.org/l.jpg",
        },
      },
    },
    [`https://openlibrary.org/isbn/${ISBN}.json`]: { works: [{ key: "/works/OL1W" }] },
    "https://openlibrary.org/works/OL1W.json": { description: { value: "Descrição da obra." } },
  }));

  assertEquals(await fonte.obter(ISBN, sinal), {
    titulo: "Livro de Teste",
    autores: ["Ana Autora", "Rui Autor"],
    descricao: "Descrição da obra.",
    capa: "https://covers.openlibrary.org/l.jpg",
  });
});

Deno.test("Open Library: sem descrição, os outros campos chegam", async () => {
  const fonte = new OpenLibrary(fetchFalso({
    [URL_DADOS]: { [`ISBN:${ISBN}`]: { title: "Livro de Teste" } },
  }));

  const dados = await fonte.obter(ISBN, sinal);
  assertEquals(dados?.titulo, "Livro de Teste");
  assertEquals(dados?.descricao, undefined);
});

Deno.test("Open Library: ISBN desconhecido devolve null", async () => {
  const fonte = new OpenLibrary(fetchFalso({ [URL_DADOS]: {} }));
  assertEquals(await fonte.obter(ISBN, sinal), null);
});
