import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

/// Caso de uso: consulta as fontes bibliográficas a partir do ISBN (US7, RF-07).
///
/// Valida o ISBN e converte-o para ISBN-13 antes de o enviar ao servidor.
class ObterDadosIsbn {
  const ObterDadosIsbn(this.repository, {this.validarIsbn = const ValidarIsbn()});

  final LivroRepository repository;
  final ValidarIsbn validarIsbn;

  Future<DadosIsbn> call(String isbn) async => repository.obterDadosIsbn(validarIsbn(isbn));
}
