import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_livro.dart';

/// Caso de uso: o bibliotecário regista um livro (US6, RF-06).
///
/// Valida os dados antes de os enviar: ISBN válido (guardado em ISBN-13),
/// título, pelo menos um autor e pelo menos um género (CL-24).
/// O servidor volta a garantir que o ISBN é único.
class RegistarLivro {
  const RegistarLivro(this.repository, {this.validarIsbn = const ValidarIsbn()});

  final LivroRepository repository;
  final ValidarIsbn validarIsbn;

  Future<Livro> call(Livro livro) async => repository.registar(prepararLivro(livro, validarIsbn));
}
