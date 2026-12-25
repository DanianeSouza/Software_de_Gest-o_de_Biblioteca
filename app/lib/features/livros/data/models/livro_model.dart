import 'package:biblioteca/features/livros/data/models/genero_model.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/campo_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';

/// Converte um livro do Supabase (com autores e géneros) em Livro, e um Livro
/// nos parâmetros da função `registar_livro` (0006).
/// Devolve a própria entidade: o Equatable só considera iguais objetos da mesma classe.
abstract final class LivroModel {
  /// Colunas a pedir ao Supabase para ler um livro completo.
  static const colunas =
      'isbn, titulo, descricao, capa_path, atualizado_em, livro_autores(ordem, autores(id, nome)), '
      'livro_generos(generos(id, nome)), origens_dados(campo, fontes_bibliograficas(nome))';

  static Livro fromJson(Map<String, dynamic> json) {
    final ligacoesAutores = [
      for (final l in (json['livro_autores'] as List? ?? const [])) l as Map<String, dynamic>,
    ]..sort((a, b) => (a['ordem'] as num).compareTo(b['ordem'] as num));

    return Livro(
      isbn: json['isbn'] as String,
      titulo: json['titulo'] as String,
      descricao: json['descricao'] as String?,
      capaPath: json['capa_path'] as String?,
      autores: [
        for (final l in ligacoesAutores)
          Autor(
            id: ((l['autores'] as Map<String, dynamic>)['id'] as num).toInt(),
            nome: (l['autores'] as Map<String, dynamic>)['nome'] as String,
          ),
      ],
      generos: [
        for (final l in (json['livro_generos'] as List? ?? const []))
          GeneroModel.fromJson((l as Map<String, dynamic>)['generos'] as Map<String, dynamic>),
      ],
      origens: _origens(json['origens_dados']),
      atualizadoEm: json['atualizado_em'] == null
          ? null
          : DateTime.parse(json['atualizado_em'] as String),
    );
  }

  /// `origens_dados(campo, fontes_bibliograficas(nome))`: só os campos que vieram de uma fonte.
  /// Um campo sem fonte foi escrito à mão (RN-07.3).
  static Map<CampoLivro, String> _origens(Object? linhas) {
    final origens = <CampoLivro, String>{};
    for (final o in (linhas as List? ?? const [])) {
      final linha = o as Map<String, dynamic>;
      final fonte = (linha['fontes_bibliograficas'] as Map<String, dynamic>?)?['nome'] as String?;
      final campo = CampoLivro.values.where((c) => c.name == linha['campo']);
      if (fonte != null && campo.isNotEmpty) origens[campo.first] = fonte;
    }
    return origens;
  }

  /// Parâmetros da função SQL `atualizar_livro` (0010).
  static Map<String, dynamic> paramsAtualizacao(String isbnAtual, Livro livro) => {
        'p_isbn_atual': isbnAtual,
        'p_isbn_novo': livro.isbn,
        'p_titulo': livro.titulo,
        'p_descricao': livro.descricao,
        'p_autores': [for (final a in livro.autores) a.nome],
        'p_generos': [for (final g in livro.generos) g.id],
        'p_versao': livro.atualizadoEm?.toUtc().toIso8601String(),
        'p_origens': {for (final o in livro.origens.entries) o.key.name: o.value},
      };

  /// Parâmetros da função SQL `registar_livro`.
  static Map<String, dynamic> paramsRegisto(Livro livro) => {
        'p_isbn': livro.isbn,
        'p_titulo': livro.titulo,
        'p_descricao': livro.descricao,
        'p_capa_path': livro.capaPath,
        'p_autores': [for (final a in livro.autores) a.nome],
        'p_generos': [for (final g in livro.generos) g.id],
        'p_origens': {for (final o in livro.origens.entries) o.key.name: o.value},
      };
}
