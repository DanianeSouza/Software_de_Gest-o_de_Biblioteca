part of 'editar_livro_bloc.dart';

sealed class EditarLivroEvent extends Equatable {
  const EditarLivroEvent();

  @override
  List<Object?> get props => [];
}

/// O formulário de edição abriu para este livro.
final class EditarLivroIniciado extends EditarLivroEvent {
  const EditarLivroIniciado(this.isbn);

  final String isbn;

  @override
  List<Object?> get props => [isbn];
}

/// "Atualizar a partir das fontes" (CA-08.7).
final class EditarLivroFontesPedidas extends EditarLivroEvent {
  const EditarLivroFontesPedidas();
}

/// O bibliotecário carregou em Guardar com os dados novos (pode trazer um ISBN corrigido).
final class EditarLivroSubmetido extends EditarLivroEvent {
  const EditarLivroSubmetido(this.livro);

  final Livro livro;

  @override
  List<Object?> get props => [livro];
}
