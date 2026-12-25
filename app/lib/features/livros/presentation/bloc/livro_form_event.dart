part of 'livro_form_bloc.dart';

sealed class LivroFormEvent extends Equatable {
  const LivroFormEvent();

  @override
  List<Object?> get props => [];
}

/// O formulário abriu (ou o utilizador pediu para tentar de novo): carrega os géneros.
final class LivroFormIniciado extends LivroFormEvent {
  const LivroFormIniciado();
}

/// O bibliotecário introduziu o ISBN: consulta as fontes (US7).
final class LivroFormIsbnSubmetido extends LivroFormEvent {
  const LivroFormIsbnSubmetido(this.isbn);

  final String isbn;

  @override
  List<Object?> get props => [isbn];
}

/// O bibliotecário carregou em Guardar.
final class LivroFormSubmetido extends LivroFormEvent {
  const LivroFormSubmetido(this.livro);

  final Livro livro;

  @override
  List<Object?> get props => [livro];
}
