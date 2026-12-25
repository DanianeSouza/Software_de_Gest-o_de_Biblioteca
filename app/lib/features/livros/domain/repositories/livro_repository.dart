import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';

/// Contrato que a camada data implementa. Os erros chegam como Failure.
abstract class LivroRepository {
  /// Lista de géneros para o formulário de registo (dados iniciais, CARD 21).
  Future<List<Genero>> obterGeneros();

  /// Guarda o livro com os seus autores e géneros numa só operação.
  /// Lança Failure se o ISBN já existir.
  Future<Livro> registar(Livro livro);
}
