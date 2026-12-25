import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';

/// Converte uma linha da função `pesquisar_livros` (0007) em LivroResumo.
/// Devolve a própria entidade: o Equatable só considera iguais objetos da mesma classe.
abstract final class LivroResumoModel {
  static LivroResumo fromJson(Map<String, dynamic> json) => LivroResumo(
        isbn: json['isbn'] as String,
        titulo: json['titulo'] as String,
        autores: [for (final a in (json['autores'] as List? ?? const [])) a as String],
        capaPath: json['capa_path'] as String?,
        exemplaresDisponiveis: (json['exemplares_disponiveis'] as num?)?.toInt() ?? 0,
      );
}
