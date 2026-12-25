import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/core/cache/cache_local.dart';
import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/data/datasources/livro_remote_data_source.dart';
import 'package:biblioteca/features/livros/data/models/detalhe_livro_model.dart';
import 'package:biblioteca/features/livros/data/models/livro_resumo_model.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_ja_existe.dart';
import 'package:biblioteca/features/livros/domain/entities/resultado_pesquisa.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/atualizar_livro.dart';

/// Implementa o contrato e traduz os erros do Supabase em mensagens claras (RNF-U05).
///
/// A pesquisa e o detalhe ficam guardados no [cache]: sem rede, devolve essa cópia
/// com a hora (card 60, CL-83). Um erro do servidor (não da rede) nunca usa a cópia.
class LivroRepositoryImpl implements LivroRepository {
  const LivroRepositoryImpl(this.remote, {this.cache});
  final LivroRemoteDataSource remote;
  final CacheLocal? cache;

  static String chavePesquisa(String? texto, int? generoId, int pagina) =>
      'pesquisa|${texto ?? ''}|${generoId ?? ''}|$pagina';
  static String chaveDetalhe(String isbn) => 'detalhe|$isbn';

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

  static const semPermissaoAlterar = Failure('Só um bibliotecário pode alterar livros.');
  static const naoAtualizado =
      Failure('Não foi possível guardar as alterações. Verifique os dados e tente de novo.');
  static const naoRegistado =
      Failure('Não foi possível registar o livro. Verifique os dados e tente de novo.');

  @override
  Future<Livro> atualizar({required String isbnAtual, required Livro livro}) async {
    try {
      final versao = await remote.atualizar(isbnAtual, livro);
      return Livro(
        isbn: livro.isbn,
        titulo: livro.titulo,
        autores: livro.autores,
        generos: livro.generos,
        descricao: livro.descricao,
        capaPath: livro.capaPath,
        origens: livro.origens,
        atualizadoEm: versao,
      );
    } on PostgrestException catch (e) {
      switch (e.code) {
        case '40001': // outro bibliotecário guardou primeiro (CA-08.8)
          throw AtualizarLivro.conflito;
        case '23505': // o ISBN corrigido já é de outro livro
          throw await _livroExistente(livro.isbn);
        case '42501':
          throw semPermissaoAlterar;
        case '22023':
          throw Failure(e.message);
        default:
          throw naoAtualizado;
      }
    } catch (_) {
      throw Failure.semRede;
    }
  }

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
        case '23505': // chave duplicada: diz qual é o livro (CA-06.4)
          throw await _livroExistente(livro.isbn);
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
      final resultado = PaginaLivros(
        livros: livros.take(porPagina).toList(),
        temMais: livros.length > porPagina,
      );
      await _guardar(chavePesquisa(texto, generoId, pagina), {
        'livros': [for (final l in resultado.livros) LivroResumoModel.toJson(l)],
        'temMais': resultado.temMais,
      });
      return resultado;
    } on PostgrestException {
      throw pesquisaFalhou;
    } catch (_) {
      final copia = await _ler(chavePesquisa(texto, generoId, pagina));
      if (copia == null) throw Failure.semRede;
      final json = copia.json as Map<String, dynamic>;
      return PaginaLivros(
        livros: [
          for (final l in json['livros'] as List) LivroResumoModel.fromJson(l as Map<String, dynamic>),
        ],
        temMais: json['temMais'] as bool? ?? false,
        copiaDe: copia.guardadoEm,
      );
    }
  }

  @override
  Future<DetalheLivro?> obterDetalhe(String isbn) async {
    try {
      final detalhe = await remote.obterDetalhe(isbn);
      if (detalhe != null) await _guardar(chaveDetalhe(isbn), DetalheLivroModel.toJson(detalhe));
      return detalhe;
    } on PostgrestException {
      throw detalheFalhou;
    } catch (_) {
      final copia = await _ler(chaveDetalhe(isbn));
      if (copia == null) throw Failure.semRede;
      final detalhe = DetalheLivroModel.fromJson(copia.json as Map<String, dynamic>);
      return DetalheLivro(
        livro: detalhe.livro,
        disponiveis: detalhe.disponiveis,
        copiaDe: copia.guardadoEm,
      );
    }
  }

  @override
  Stream<int> observarDisponiveis(String isbn) => remote.observarDisponiveis(isbn);

  @override
  Future<List<Autor>> sugerirAutores(String nome) async {
    try {
      return await remote.sugerirAutores(nome);
    } catch (_) {
      return const []; // é só uma ajuda: sem sugestões, o registo continua
    }
  }

  /// CA-06.4: o livro que já tem este ISBN, ou a mensagem genérica se não se conseguir ler.
  Future<Failure> _livroExistente(String isbn) async {
    try {
      final existente = await remote.obterDetalhe(isbn);
      if (existente != null) {
        return LivroJaExiste(isbn: isbn, titulo: existente.livro.titulo);
      }
    } catch (_) {}
    return isbnRepetido;
  }

  /// Um problema na cópia local nunca impede de mostrar os dados do servidor.
  Future<void> _guardar(String chave, Object json) async {
    try {
      await cache?.guardar(chave, json);
    } catch (_) {}
  }

  Future<EntradaCache?> _ler(String chave) async {
    try {
      return await cache?.ler(chave);
    } catch (_) {
      return null;
    }
  }
}
