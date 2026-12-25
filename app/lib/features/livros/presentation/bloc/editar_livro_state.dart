part of 'editar_livro_bloc.dart';

enum EditarLivroEstado {
  inicial,
  aCarregar,
  pronto,
  aConsultarFontes,
  aGuardar,
  guardado,

  /// Outro bibliotecário guardou primeiro: [EditarLivroState.livro] tem os dados mais recentes.
  conflito,
  falhou,
}

final class EditarLivroState extends Equatable {
  const EditarLivroState({
    this.estado = EditarLivroEstado.inicial,
    this.livro,
    this.generos = const [],
    this.mensagemErro,
    this.dadosIsbn,
    this.aviso,
  });

  final EditarLivroEstado estado;

  /// Os dados como estão no servidor, com a versão (`atualizadoEm`).
  final Livro? livro;
  final List<Genero> generos;
  final String? mensagemErro;

  /// Valores de cada fonte, para mostrar ao lado dos atuais (CA-08.7).
  final DadosIsbn? dadosIsbn;

  /// Aviso que não impede a edição (ex.: "Google Books indisponível").
  final String? aviso;

  static const _manter = Object();

  /// [mensagemErro], [dadosIsbn] e [aviso] podem ser postos a null de propósito.
  EditarLivroState copyWith({
    EditarLivroEstado? estado,
    Livro? livro,
    List<Genero>? generos,
    Object? mensagemErro = _manter,
    Object? dadosIsbn = _manter,
    Object? aviso = _manter,
  }) {
    return EditarLivroState(
      estado: estado ?? this.estado,
      livro: livro ?? this.livro,
      generos: generos ?? this.generos,
      mensagemErro: identical(mensagemErro, _manter) ? this.mensagemErro : mensagemErro as String?,
      dadosIsbn: identical(dadosIsbn, _manter) ? this.dadosIsbn : dadosIsbn as DadosIsbn?,
      aviso: identical(aviso, _manter) ? this.aviso : aviso as String?,
    );
  }

  @override
  List<Object?> get props => [estado, livro, generos, mensagemErro, dadosIsbn, aviso];
}
