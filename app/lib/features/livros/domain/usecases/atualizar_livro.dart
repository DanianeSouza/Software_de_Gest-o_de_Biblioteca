import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_livro.dart';

/// Caso de uso: o bibliotecário altera os dados de um livro, incluindo corrigir o
/// ISBN (US8, RF-08, CL-28). As regras são as do registo (RN-08.2).
///
/// O [Livro.atualizadoEm] é a versão que o formulário abriu: se outro bibliotecário
/// guardou entretanto, o servidor recusa com [conflito] (RN-08.6, CA-08.8).
class AtualizarLivro {
  const AtualizarLivro(this.repository, {this.validarIsbn = const ValidarIsbn()});

  final LivroRepository repository;
  final ValidarIsbn validarIsbn;

  static const conflito =
      Failure('O livro foi alterado por outro bibliotecário. Veja os dados mais recentes.');
  static const semVersao = Failure('Abra o livro outra vez antes de guardar.');

  /// [isbnAtual] é o ISBN que o livro tem agora; [livro] traz os dados novos.
  Future<Livro> call({required String isbnAtual, required Livro livro}) async {
    if (livro.atualizadoEm == null) throw semVersao;
    return repository.atualizar(isbnAtual: isbnAtual, livro: prepararLivro(livro, validarIsbn));
  }
}
