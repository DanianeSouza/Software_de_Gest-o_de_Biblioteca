import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/data/datasources/exemplar_remote_data_source.dart';
import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';
import 'package:biblioteca/features/livros/domain/repositories/exemplar_repository.dart';

/// Implementa o contrato e traduz os erros do Supabase em mensagens claras (RNF-U05).
class ExemplarRepositoryImpl implements ExemplarRepository {
  const ExemplarRepositoryImpl(this.remote);
  final ExemplarRemoteDataSource remote;

  static const livroNaoExiste = Failure('O livro não existe.');
  static const semPermissao = Failure('Só um bibliotecário pode gerir exemplares.');
  static const naoGuardado = Failure('Não foi possível guardar o exemplar. Tente de novo.');
  static const naoCarregado = Failure('Não foi possível carregar os exemplares. Tente de novo.');

  @override
  Future<List<Exemplar>> obterExemplares(String isbn) =>
      _traduzir(() => remote.obterExemplares(isbn), naoCarregado);

  @override
  Future<String> registar(String isbn, EstadoConservacao conservacao) =>
      _traduzir(() => remote.registar(isbn, conservacao), naoGuardado);

  @override
  Future<int> retirar(String codigo, String motivo) =>
      _traduzir(() => remote.retirar(codigo, motivo), naoGuardado);

  @override
  Future<void> repor(String codigo, EstadoConservacao conservacao) =>
      _traduzir(() => remote.repor(codigo, conservacao), naoGuardado);

  Future<T> _traduzir<T>(Future<T> Function() pedido, Failure outro) async {
    try {
      return await pedido();
    } on PostgrestException catch (e) {
      switch (e.code) {
        case '22023': // regra do servidor: a mensagem já é para o utilizador
          throw Failure(e.message);
        case '23503': // chave estrangeira: o ISBN não existe
          throw livroNaoExiste;
        case '42501': // RLS
          throw semPermissao;
        default:
          throw outro;
      }
    } catch (_) {
      throw Failure.semRede;
    }
  }
}
