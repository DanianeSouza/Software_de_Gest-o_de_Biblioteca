part of 'detalhe_livro_bloc.dart';

enum DetalheLivroEstado { inicial, aCarregar, pronto, naoEncontrado, falhou }

final class DetalheLivroState extends Equatable {
  const DetalheLivroState({
    this.estado = DetalheLivroEstado.inicial,
    this.detalhe,
    this.mensagemErro,
  });

  final DetalheLivroEstado estado;
  final DetalheLivro? detalhe;

  /// "Livro não encontrado" (CA-10.5) ou outro erro.
  final String? mensagemErro;

  @override
  List<Object?> get props => [estado, detalhe, mensagemErro];
}
