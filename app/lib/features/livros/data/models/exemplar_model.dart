import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';

/// Converte uma linha da tabela `exemplares` em Exemplar.
/// Devolve a própria entidade: o Equatable só considera iguais objetos da mesma classe.
abstract final class ExemplarModel {
  static const colunas = 'codigo, isbn, estado_conservacao, estado_circulacao, motivo_retirada';

  static Exemplar fromJson(Map<String, dynamic> json) => Exemplar(
        codigo: json['codigo'] as String,
        isbn: json['isbn'] as String,
        conservacao: EstadoConservacao.deValor(json['estado_conservacao'] as String),
        circulacao: EstadoCirculacao.deValor(json['estado_circulacao'] as String),
        motivoRetirada: json['motivo_retirada'] as String?,
      );
}
