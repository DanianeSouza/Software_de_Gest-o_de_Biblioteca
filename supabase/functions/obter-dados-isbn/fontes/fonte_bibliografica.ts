/**
 * Interface comum a todas as fontes bibliográficas (AD3, RNF-S04).
 *
 * Para acrescentar uma fonte nova: criar uma classe que implementa esta
 * interface, juntá-la em `registo.ts` e inserir uma linha com o mesmo nome
 * na tabela `fontes_bibliograficas`. A app não muda.
 */
export interface FonteBibliografica {
  /** Igual à coluna `nome` da tabela `fontes_bibliograficas`. */
  readonly nome: string;

  /**
   * Dados do livro com este ISBN-13, ou `null` se a fonte não o conhece.
   * Lança um erro se a fonte não responder ou responder com erro.
   */
  obter(isbn: string, signal: AbortSignal): Promise<DadosFonte | null>;
}

/** O que uma fonte sabe sobre um livro. Um campo em falta fica `undefined`. */
export interface DadosFonte {
  titulo?: string;
  autores?: string[];
  descricao?: string;
  /** URL https da imagem da capa. */
  capa?: string;
}

/** Tira espaços a mais e devolve `undefined` para texto vazio. */
export function limpar(texto: unknown): string | undefined {
  if (typeof texto !== "string") return undefined;
  const limpo = texto.replace(/<[^>]*>/g, " ").replace(/\s+/g, " ").trim();
  return limpo === "" ? undefined : limpo;
}
