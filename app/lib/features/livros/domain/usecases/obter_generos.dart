import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';

/// Caso de uso: lista os géneros para o formulário de registo (CL-24).
class ObterGeneros {
  const ObterGeneros(this.repository);

  final LivroRepository repository;

  Future<List<Genero>> call() => repository.obterGeneros();
}
