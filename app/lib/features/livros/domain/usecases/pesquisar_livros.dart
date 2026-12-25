import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/resultado_pesquisa.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

/// Caso de uso: pesquisar o catálogo por texto (título ou autor) e por género
/// (US11, RF-11). Funciona sem sessão iniciada (RN-11.5).
class PesquisarLivros {
  const PesquisarLivros(this.repository, {this.validarIsbn = const ValidarIsbn()});

  final LivroRepository repository;
  final ValidarIsbn validarIsbn;

  /// Só dígitos, hífenes, espaços e um X final: pode ser um ISBN.
  static final _pareceIsbn = RegExp(r'^[0-9][0-9\- ]{8,15}[0-9Xx]$');

  Future<ResultadoPesquisa> call({String texto = '', int? generoId, int pagina = 0}) async {
    final limpo = texto.trim();

    // RN-11.1: um ISBN válido abre logo o detalhe (CA-11.7)
    if (_pareceIsbn.hasMatch(limpo)) {
      try {
        return IsbnPesquisado(validarIsbn(limpo));
      } on Failure {
        // não é um ISBN válido: pesquisa como texto
      }
    }

    return repository.pesquisar(
      texto: limpo.isEmpty ? null : limpo,
      generoId: generoId,
      pagina: pagina,
    );
  }
}
