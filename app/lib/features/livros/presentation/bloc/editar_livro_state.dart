part of 'editar_livro_bloc.dart';

enum EditarLivroEstado {
  inicial,
  aCarregar,
  pronto,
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
  });

  final EditarLivroEstado estado;

  /// Os dados como estão no servidor, com a versão (`atualizadoEm`).
  final Livro? livro;
  final List<Genero> generos;
  final String? mensagemErro;

  static const _manter = Object();

  /// [mensagemErro] pode ser posto a null de propósito.
  EditarLivroState copyWith({
    EditarLivroEstado? estado,
    Livro? livro,
    List<Genero>? generos,
    Object? mensagemErro = _manter,
  }) {
    return EditarLivroState(
      estado: estado ?? this.estado,
      livro: livro ?? this.livro,
      generos: generos ?? this.generos,
      mensagemErro: identical(mensagemErro, _manter) ? this.mensagemErro : mensagemErro as String?,
    );
  }

  @override
  List<Object?> get props => [estado, livro, generos, mensagemErro];
}
