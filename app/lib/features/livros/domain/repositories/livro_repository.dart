import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/entities/resultado_pesquisa.dart';

/// Contrato que a camada data implementa. Os erros chegam como Failure.
abstract class LivroRepository {
  /// Lista de géneros para o formulário de registo (dados iniciais, CARD 21).
  Future<List<Genero>> obterGeneros();

  /// Guarda o livro com os seus autores e géneros numa só operação.
  /// Lança Failure se o ISBN já existir.
  Future<Livro> registar(Livro livro);

  /// Valores de cada fonte bibliográfica para este ISBN-13 (US7).
  Future<DadosIsbn> obterDadosIsbn(String isbn);

  /// Uma página (20 livros) da pesquisa por texto e/ou género (US11).
  /// [pagina] começa em 0.
  Future<PaginaLivros> pesquisar({String? texto, int? generoId, int pagina = 0});

  /// O detalhe de um livro (ISBN-13), ou null se não existir (US10).
  Future<DetalheLivro?> obterDetalhe(String isbn);

  /// O nº de exemplares disponíveis sempre que muda (Supabase Realtime).
  Stream<int> observarDisponiveis(String isbn);
}
