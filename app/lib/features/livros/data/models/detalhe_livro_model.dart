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

  /// O mesmo formato do [fromJson] (o do PostgREST), para a cópia local (card 60).
  static Map<String, dynamic> toJson(DetalheLivro detalhe) {
    final livro = detalhe.livro;
    return {
      'isbn': livro.isbn,
      'titulo': livro.titulo,
      'descricao': livro.descricao,
      'capa_path': livro.capaPath,
      'atualizado_em': livro.atualizadoEm?.toUtc().toIso8601String(),
      'livro_autores': [
        for (var i = 0; i < livro.autores.length; i++)
          {
            'ordem': i + 1,
            'autores': {'id': livro.autores[i].id ?? 0, 'nome': livro.autores[i].nome},
          },
      ],
      'livro_generos': [
        for (final g in livro.generos)
          {
            'generos': {'id': g.id, 'nome': g.nome},
          },
      ],
      'origens_dados': [
        for (final o in livro.origens.entries)
          {
            'campo': o.key.name,
            'fontes_bibliograficas': {'nome': o.value},
          },
      ],
      'disponibilidade_livros': {'exemplares_disponiveis': detalhe.disponiveis},
    };
  }
}
