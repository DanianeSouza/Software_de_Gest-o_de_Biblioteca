import { DadosFonte, FonteBibliografica } from "./fontes/fonte_bibliografica.ts";

/** Tempo máximo de cada fonte (UC11, fluxo 2a). */
export const TEMPO_LIMITE_MS = 5000;

export type Campo = "titulo" | "autores" | "descricao" | "capa";
export const CAMPOS: Campo[] = ["titulo", "autores", "descricao", "capa"];

/** Um valor possível para um campo e as fontes que o deram. */
export interface Opcao<T> {
  valor: T;
  fontes: string[];
}

export interface Resultado {
  isbn: string;
  /** `false` quando nenhuma fonte conhece o ISBN (CA-07.5). */
  encontrado: boolean;
  campos: {
    titulo: Opcao<string>[];
    autores: Opcao<string[]>[];
    descricao: Opcao<string>[];
    capa: Opcao<string>[];
  };
  /** Fontes que não responderam a tempo ou deram erro (CA-07.4). */
  indisponiveis: string[];
  obtidoEm: string;
}

/**
 * Consulta todas as fontes em paralelo e junta, campo a campo, o valor de cada
 * uma. Não escolhe entre fontes: quem escolhe é o bibliotecário (RN-07.2).
 */
export async function combinar(
  isbn: string,
  fontes: FonteBibliografica[],
  tempoLimiteMs = TEMPO_LIMITE_MS,
): Promise<Resultado> {
  const respostas = await Promise.allSettled(
    fontes.map((f) => comTempoLimite(f, isbn, tempoLimiteMs)),
  );

  const resultado: Resultado = {
    isbn,
    encontrado: false,
    campos: { titulo: [], autores: [], descricao: [], capa: [] },
    indisponiveis: [],
    obtidoEm: new Date().toISOString(),
  };

  respostas.forEach((resposta, i) => {
    const fonte = fontes[i].nome;
    if (resposta.status === "rejected") {
      resultado.indisponiveis.push(fonte);
      return;
    }
    const dados = resposta.value;
    if (!dados) return;

    juntar(resultado.campos.titulo, dados.titulo, fonte);
    juntar(resultado.campos.autores, dados.autores?.length ? dados.autores : undefined, fonte);
    juntar(resultado.campos.descricao, dados.descricao, fonte);
    juntar(resultado.campos.capa, dados.capa, fonte);
  });

  resultado.encontrado = CAMPOS.some((c) => resultado.campos[c].length > 0);
  return resultado;
}

/** Valores iguais aparecem uma só vez, com as duas fontes (UC11, fluxo 3a). */
function juntar<T extends string | string[]>(
  opcoes: Opcao<T>[],
  valor: T | undefined,
  fonte: string,
) {
  if (valor === undefined) return;
  const existente = opcoes.find((o) => chave(o.valor) === chave(valor));
  if (existente) existente.fontes.push(fonte);
  else opcoes.push({ valor, fontes: [fonte] });
}

/** Compara sem ligar a maiúsculas, acentos nem pontuação. */
function chave(valor: string | string[]): string {
  const texto = Array.isArray(valor) ? valor.join("|") : valor;
  return texto.normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^\p{L}\p{N}|]+/gu, "")
    .toLowerCase();
}

function comTempoLimite(
  fonte: FonteBibliografica,
  isbn: string,
  ms: number,
): Promise<DadosFonte | null> {
  const controlo = new AbortController();
  let temporizador: ReturnType<typeof setTimeout> | undefined;
  const limite = new Promise<never>((_, rejeitar) => {
    temporizador = setTimeout(() => {
      controlo.abort();
      rejeitar(new Error(`${fonte.nome} não respondeu em ${ms} ms`));
    }, ms);
  });
  return Promise.race([fonte.obter(isbn, controlo.signal), limite])
    .finally(() => clearTimeout(temporizador));
}
