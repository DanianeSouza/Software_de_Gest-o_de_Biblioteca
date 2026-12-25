import 'package:equatable/equatable.dart';

import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';

/// O que uma pesquisa devolve: uma página de livros, ou um ISBN para abrir logo
/// o detalhe (RN-11.1, CA-11.7).
sealed class ResultadoPesquisa extends Equatable {
  const ResultadoPesquisa();
}

/// Uma página de resultados (20 livros, RN-11.3).
final class PaginaLivros extends ResultadoPesquisa {
  const PaginaLivros({required this.livros, required this.temMais});

  final List<LivroResumo> livros;

  /// Há mais resultados para carregar ao descer (CA-11.5).
  final bool temMais;

  @override
  List<Object?> get props => [livros, temMais];
}

/// O texto escrito era um ISBN válido: abre o detalhe deste ISBN-13.
final class IsbnPesquisado extends ResultadoPesquisa {
  const IsbnPesquisado(this.isbn);

  final String isbn;

  @override
  List<Object?> get props => [isbn];
}
