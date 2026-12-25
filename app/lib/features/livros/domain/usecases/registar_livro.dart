import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

/// Caso de uso: o bibliotecário regista um livro (US6, RF-06).
///
/// Valida os dados antes de os enviar: ISBN válido (guardado em ISBN-13),
/// título, pelo menos um autor e pelo menos um género (CL-24).
/// O servidor volta a garantir que o ISBN é único.
class RegistarLivro {
  const RegistarLivro(this.repository, {this.validarIsbn = const ValidarIsbn()});

  final LivroRepository repository;
  final ValidarIsbn validarIsbn;

  Future<Livro> call(Livro livro) async {
    final isbn = validarIsbn(livro.isbn);

    final titulo = livro.titulo.trim();
    if (titulo.isEmpty) {
      throw const Failure('Escreva o título do livro.');
    }

    final autores = [
      for (final a in livro.autores)
        if (a.nome.trim().isNotEmpty) Autor(id: a.id, nome: a.nome.trim()),
    ];
    if (autores.isEmpty) {
      throw const Failure('Indique pelo menos um autor.');
    }

    if (livro.generos.isEmpty) {
      throw const Failure('Escolha pelo menos um género.');
    }

    final descricao = livro.descricao?.trim();
    return repository.registar(Livro(
      isbn: isbn,
      titulo: titulo,
      autores: autores,
      generos: livro.generos,
      descricao: (descricao == null || descricao.isEmpty) ? null : descricao,
      capaPath: livro.capaPath,
      origens: livro.origens,
    ));
  }
}
