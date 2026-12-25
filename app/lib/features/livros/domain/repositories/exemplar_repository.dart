import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';

/// Contrato que a camada data implementa para os exemplares (US9). Os erros chegam como Failure.
abstract class ExemplarRepository {
  /// Exemplares de um livro, por código.
  Future<List<Exemplar>> obterExemplares(String isbn);

  /// Cria um exemplar Disponível e devolve o código gerado pelo servidor.
  Future<String> registar(String isbn, EstadoConservacao conservacao);

  /// Retira de circulação. Devolve o nº de reservas em espera que ficam sem
  /// exemplares em circulação (CA-09.9).
  Future<int> retirar(String codigo, String motivo);

  /// Volta a pôr em circulação, com o estado de conservação atualizado.
  Future<void> repor(String codigo, EstadoConservacao conservacao);
}
