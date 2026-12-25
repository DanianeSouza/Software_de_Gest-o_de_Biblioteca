import 'package:biblioteca/features/livros/data/models/livro_model.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';

/// Converte um livro com a sua linha de `disponibilidade_livros` (0009) em DetalheLivro.
abstract final class DetalheLivroModel {
  /// Colunas a pedir: o livro completo e só o nº de disponíveis (RN-10.2).
  static const colunas = '${LivroModel.colunas}, disponibilidade_livros(exemplares_disponiveis)';

  static DetalheLivro fromJson(Map<String, dynamic> json) {
    // O PostgREST devolve a ligação 1-para-1 como objeto (ou lista, em versões antigas)
    final ligacao = json['disponibilidade_livros'];
    final linha = switch (ligacao) {
      Map<String, dynamic>() => ligacao,
      List() when ligacao.isNotEmpty => ligacao.first as Map<String, dynamic>,
      _ => null,
    };

    return DetalheLivro(
      livro: LivroModel.fromJson(json),
      disponiveis: (linha?['exemplares_disponiveis'] as num?)?.toInt() ?? 0,
    );
  }
}
