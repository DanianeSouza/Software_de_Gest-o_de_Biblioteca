part of 'exemplares_bloc.dart';

sealed class ExemplaresEvent extends Equatable {
  const ExemplaresEvent();

  @override
  List<Object?> get props => [];
}

/// O ecrã de exemplares de um livro abriu.
final class ExemplaresPedidos extends ExemplaresEvent {
  const ExemplaresPedidos(this.isbn);

  final String isbn;

  @override
  List<Object?> get props => [isbn];
}

/// O bibliotecário registou um exemplar novo (CA-09.1).
final class ExemplarAdicionado extends ExemplaresEvent {
  const ExemplarAdicionado(this.conservacao);

  final EstadoConservacao conservacao;

  @override
  List<Object?> get props => [conservacao];
}

/// O bibliotecário retirou um exemplar de circulação (CA-09.3).
final class ExemplarRetirado extends ExemplaresEvent {
  const ExemplarRetirado({required this.codigo, required this.motivo});

  final String codigo;
  final String motivo;

  @override
  List<Object?> get props => [codigo, motivo];
}

/// O bibliotecário voltou a pôr um exemplar em circulação (CA-09.7).
final class ExemplarReposto extends ExemplaresEvent {
  const ExemplarReposto({required this.codigo, required this.conservacao});

  final String codigo;
  final EstadoConservacao conservacao;

  @override
  List<Object?> get props => [codigo, conservacao];
}
