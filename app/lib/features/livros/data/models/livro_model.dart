import 'package:biblioteca/features/livros/data/models/genero_model.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';

/// Converte um livro do Supabase (com autores e géneros) em Livro, e um Livro
/// nos parâmetros da função `registar_livro` (0006).
/// Devolve a própria entidade: o Equatable só considera iguais objetos da mesma classe.
abstract final class LivroModel {
  /// Colunas a pedir ao Supabase para ler um livro completo.
  static const colunas =
      'isbn, titulo, descricao, capa_path, livro_autores(ordem, autores(id, nome)), livro_generos(generos(id, nome))';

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
    );
  }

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
