import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/data/datasources/livro_remote_data_source.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/entities/resultado_pesquisa.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';

/// Implementa o contrato e traduz os erros do Supabase em mensagens claras (RNF-U05).
class LivroRepositoryImpl implements LivroRepository {
  const LivroRepositoryImpl(this.remote);
  final LivroRemoteDataSource remote;

  static const isbnRepetido = Failure('Já existe um livro com este ISBN.');
  static const semPermissao = Failure('Só um bibliotecário pode registar livros.');
  static const fontesIndisponiveis =
      Failure('Não foi possível consultar as fontes. Preencha os dados à mão.');
  static const sessaoTerminou = Failure('A sessão terminou. Inicie sessão de novo.');
  static const soBibliotecarioConsulta =
      Failure('Só um bibliotecário pode consultar as fontes.');
  static const detalheFalhou = Failure('Não foi possível abrir o livro. Tente de novo.');
  static const pesquisaFalhou = Failure('Não foi possível pesquisar. Tente de novo.');

  /// Livros por página (RN-11.3).
  static const porPagina = 20;

  static const naoRegistado =
      Failure('Não foi possível registar o livro. Verifique os dados e tente de novo.');

  @override
  Future<List<Genero>> obterGeneros() async {
    try {
      return await remote.obterGeneros();
    } on PostgrestException {
      throw const Failure('Não foi possível carregar os géneros. Tente de novo.');
    } catch (_) {
      throw Failure.semRede;
    }
  }

  @override
  Future<Livro> registar(Livro livro) async {
    try {
      await remote.registar(livro);
      return livro;
    } on PostgrestException catch (e) {
      switch (e.code) {
        case '23505': // chave duplicada
          throw isbnRepetido;
        case '42501': // RLS: não é bibliotecário
          throw semPermissao;
        case '22023': // dados inválidos: a mensagem do servidor já é para o utilizador
          throw Failure(e.message);
        default:
          throw naoRegistado;
      }
    } catch (_) {
      throw Failure.semRede;
    }
  }

  @override
  Future<DadosIsbn> obterDadosIsbn(String isbn) async {
    try {
      return await remote.obterDadosIsbn(isbn);
    } on FunctionException catch (e) {
      switch (e.status) {
        case 401: // sem sessão válida
          throw sessaoTerminou;
        case 403: // a função só aceita bibliotecários
          throw soBibliotecarioConsulta;
        default:
          throw fontesIndisponiveis; // o livro pode ser registado à mão (RNF-R04)
      }
    } catch (_) {
      throw Failure.semRede;
    }
  }

  @override
  Future<PaginaLivros> pesquisar({String? texto, int? generoId, int pagina = 0}) async {
    try {
      // pede mais um para saber se há outra página
      final livros = await remote.pesquisar(
        texto: texto,
        generoId: generoId,
        limite: porPagina + 1,
        desvio: pagina * porPagina,
      );
      return PaginaLivros(
        livros: livros.take(porPagina).toList(),
        temMais: livros.length > porPagina,
      );
    } on PostgrestException {
      throw pesquisaFalhou;
    } catch (_) {
      throw Failure.semRede;
    }
  }

  @override
  Future<DetalheLivro?> obterDetalhe(String isbn) async {
    try {
      return await remote.obterDetalhe(isbn);
    } on PostgrestException {
      throw detalheFalhou;
    } catch (_) {
      throw Failure.semRede;
    }
  }

  @override
  Stream<int> observarDisponiveis(String isbn) => remote.observarDisponiveis(isbn);
}
