import { assertEquals } from "jsr:@std/assert@1";

import { combinar } from "../obter-dados-isbn/combinar.ts";
import { DadosFonte, FonteBibliografica } from "../obter-dados-isbn/fontes/fonte_bibliografica.ts";

const ISBN = "9789720046710";

/** Fonte simulada: devolve dados fixos, null, um erro ou demora. */
function fonte(nome: string, dados: DadosFonte | null | Error, demoraMs = 0): FonteBibliografica {
  return {
    nome,
    obter: () =>
      new Promise((resolver, rejeitar) =>
        setTimeout(() => (dados instanceof Error ? rejeitar(dados) : resolver(dados)), demoraMs)
      ),
  };
}

Deno.test("CA-07.1: mostra o valor de cada fonte com a etiqueta", async () => {
  const r = await combinar(ISBN, [
    fonte("Google Books", { titulo: "Ensaio sobre a Cegueira", descricao: "Curta." }),
    fonte("Open Library", { titulo: "Ensaio Sobre a Cegueira", descricao: "Uma descrição longa." }),
  ]);

  assertEquals(r.encontrado, true);
  // 3a: o mesmo título (só muda uma maiúscula) aparece uma vez, com as duas fontes
  assertEquals(r.campos.titulo, [
    { valor: "Ensaio sobre a Cegueira", fontes: ["Google Books", "Open Library"] },
  ]);
  assertEquals(r.campos.descricao, [
    { valor: "Curta.", fontes: ["Google Books"] },
    { valor: "Uma descrição longa.", fontes: ["Open Library"] },
  ]);
  assertEquals(r.indisponiveis, []);
});

Deno.test("CA-07.3: só uma fonte conhece o ISBN", async () => {
  const r = await combinar(ISBN, [
    fonte("Google Books", null),
    fonte("Open Library", { titulo: "Só aqui", autores: ["Ana"] }),
  ]);

  assertEquals(r.campos.titulo, [{ valor: "Só aqui", fontes: ["Open Library"] }]);
  assertEquals(r.campos.autores, [{ valor: ["Ana"], fontes: ["Open Library"] }]);
  assertEquals(r.campos.capa, []);
});

Deno.test("CA-07.4: uma fonte com erro aparece como indisponível", async () => {
  const r = await combinar(ISBN, [
    fonte("Google Books", new Error("503")),
    fonte("Open Library", { titulo: "T" }),
  ]);

  assertEquals(r.indisponiveis, ["Google Books"]);
  assertEquals(r.campos.titulo, [{ valor: "T", fontes: ["Open Library"] }]);
});

Deno.test("2a: uma fonte que passa do tempo limite fica indisponível", async () => {
  const r = await combinar(ISBN, [
    fonte("Google Books", { titulo: "Tarde" }, 200),
    fonte("Open Library", { titulo: "A tempo" }),
  ], 50);

  assertEquals(r.indisponiveis, ["Google Books"]);
  assertEquals(r.campos.titulo, [{ valor: "A tempo", fontes: ["Open Library"] }]);
});

Deno.test("CA-07.5: nenhuma fonte conhece o ISBN", async () => {
  const r = await combinar(ISBN, [fonte("Google Books", null), fonte("Open Library", null)]);

  assertEquals(r.encontrado, false);
  assertEquals(r.indisponiveis, []);
});

Deno.test("CA-07.7: uma fonte nova entra sem mudar o resto", async () => {
  const r = await combinar(ISBN, [
    fonte("Google Books", { titulo: "T" }),
    fonte("Biblioteca Nacional", { titulo: "T", capa: "https://bn.pt/capa.jpg" }),
  ]);

  assertEquals(r.campos.titulo, [{ valor: "T", fontes: ["Google Books", "Biblioteca Nacional"] }]);
  assertEquals(r.campos.capa, [{
    valor: "https://bn.pt/capa.jpg",
    fontes: ["Biblioteca Nacional"],
  }]);
});
