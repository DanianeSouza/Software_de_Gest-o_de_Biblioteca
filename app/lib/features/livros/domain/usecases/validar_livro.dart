import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

/// Regras comuns ao registo (RF-06) e à atualização (RF-08, RN-08.2) de um livro:
/// ISBN válido (guardado em ISBN-13), título, pelo menos um autor e um género.
/// Devolve o livro pronto a enviar, com os textos sem espaços a mais.
Livro prepararLivro(Livro livro, ValidarIsbn validarIsbn) {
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
  return Livro(
    isbn: isbn,
    titulo: titulo,
    autores: autores,
    generos: livro.generos,
    descricao: (descricao == null || descricao.isEmpty) ? null : descricao,
    capaPath: livro.capaPath,
    origens: livro.origens,
    atualizadoEm: livro.atualizadoEm,
  );
}
