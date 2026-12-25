import 'package:equatable/equatable.dart';

/// Um livro numa lista de resultados (US11): só o que a lista mostra.
class LivroResumo extends Equatable {
  const LivroResumo({
    required this.isbn,
    required this.titulo,
    this.autores = const [],
    this.capaPath,
    this.exemplaresDisponiveis = 0,
  });

  final String isbn;
  final String titulo;
  final List<String> autores;

  /// Caminho da capa; a lista mostra uma miniatura (RN-11.3).
  final String? capaPath;

  final int exemplaresDisponiveis;

  @override
  List<Object?> get props => [isbn, titulo, autores, capaPath, exemplaresDisponiveis];
}
