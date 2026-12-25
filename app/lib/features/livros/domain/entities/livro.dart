import 'package:equatable/equatable.dart';

import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';

/// Um livro do catálogo, identificado pelo ISBN-13 (CL-20).
class Livro extends Equatable {
  const Livro({
    required this.isbn,
    required this.titulo,
    required this.autores,
    required this.generos,
    this.descricao,
    this.capaPath,
  });

  final String isbn;
  final String titulo;
  final List<Autor> autores;
  final List<Genero> generos;
  final String? descricao;

  /// Caminho da capa no bucket `capas` do Storage (BD6).
  final String? capaPath;

  @override
  List<Object?> get props => [isbn, titulo, autores, generos, descricao, capaPath];
}
