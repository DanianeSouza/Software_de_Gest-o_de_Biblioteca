import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

/// Caso de uso: o detalhe de um livro pelo ISBN-10 ou ISBN-13 (US10, RN-10.3).
class ObterDetalheLivro {
  const ObterDetalheLivro(this.repository, {this.validarIsbn = const ValidarIsbn()});

  final LivroRepository repository;
  final ValidarIsbn validarIsbn;

  static const naoEncontrado = Failure('Livro não encontrado'); // CA-10.5

  Future<DetalheLivro> call(String isbn) async {
    final detalhe = await repository.obterDetalhe(validarIsbn(isbn));
    if (detalhe == null) throw naoEncontrado;
    return detalhe;
  }
}

/// Caso de uso: o nº de exemplares disponíveis ao vivo (Supabase Realtime).
class ObservarDisponiveis {
  const ObservarDisponiveis(this.repository);

  final LivroRepository repository;

  /// [isbn] já em ISBN-13 (vem do detalhe).
  Stream<int> call(String isbn) => repository.observarDisponiveis(isbn);
}
