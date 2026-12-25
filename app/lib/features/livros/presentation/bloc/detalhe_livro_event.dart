part of 'detalhe_livro_bloc.dart';

sealed class DetalheLivroEvent extends Equatable {
  const DetalheLivroEvent();

  @override
  List<Object?> get props => [];
}

/// Abrir o detalhe de um livro (ISBN-10 ou ISBN-13).
final class DetalheLivroPedido extends DetalheLivroEvent {
  const DetalheLivroPedido(this.isbn);

  final String isbn;

  @override
  List<Object?> get props => [isbn];
}

/// O Realtime avisou que o nº de disponíveis mudou (só o Bloc o usa).
final class _DisponiveisMudaram extends DetalheLivroEvent {
  const _DisponiveisMudaram(this.disponiveis);

  final int disponiveis;

  @override
  List<Object?> get props => [disponiveis];
}
