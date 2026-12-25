part of 'pesquisa_bloc.dart';

enum PesquisaEstado {
  inicial,
  aPesquisar,
  resultados,

  /// "Nenhum livro encontrado" (CA-11.6)
  semResultados,
  aCarregarMais,

  /// O texto era um ISBN: o ecrã abre o detalhe de [PesquisaState.isbnDetalhe].
  abrirDetalhe,
  falhou,
}

final class PesquisaState extends Equatable {
  const PesquisaState({
    this.estado = PesquisaEstado.inicial,
    this.texto = '',
    this.generoId,
    this.generos = const [],
    this.livros = const [],
    this.temMais = false,
    this.pagina = 0,
    this.mensagemErro,
    this.isbnDetalhe,
    this.copiaDe,
  });

  final PesquisaEstado estado;
  final String texto;

  /// Género escolhido no filtro; null = todos.
  final int? generoId;

  final List<Genero> generos;
  final List<LivroResumo> livros;
  final bool temMais;

  /// Última página carregada (começa em 0).
  final int pagina;

  final String? mensagemErro;
  final String? isbnDetalhe;

  /// Sem rede: a hora da cópia local que está a ser mostrada (null = dados do servidor).
  final DateTime? copiaDe;

  static const _manter = Object();

  /// [generoId], [mensagemErro], [isbnDetalhe] e [copiaDe] podem ser postos a null de propósito.
  PesquisaState copyWith({
    PesquisaEstado? estado,
    String? texto,
    Object? generoId = _manter,
    List<Genero>? generos,
    List<LivroResumo>? livros,
    bool? temMais,
    int? pagina,
    Object? mensagemErro = _manter,
    Object? isbnDetalhe = _manter,
    Object? copiaDe = _manter,
  }) {
    return PesquisaState(
      estado: estado ?? this.estado,
      texto: texto ?? this.texto,
      generoId: identical(generoId, _manter) ? this.generoId : generoId as int?,
      generos: generos ?? this.generos,
      livros: livros ?? this.livros,
      temMais: temMais ?? this.temMais,
      pagina: pagina ?? this.pagina,
      mensagemErro: identical(mensagemErro, _manter) ? this.mensagemErro : mensagemErro as String?,
      isbnDetalhe: identical(isbnDetalhe, _manter) ? this.isbnDetalhe : isbnDetalhe as String?,
      copiaDe: identical(copiaDe, _manter) ? this.copiaDe : copiaDe as DateTime?,
    );
  }

  @override
  List<Object?> get props =>
      [estado, texto, generoId, generos, livros, temMais, pagina, mensagemErro, isbnDetalhe, copiaDe];
}
