import 'package:equatable/equatable.dart';

import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/campo_livro.dart';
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
    this.origens = const {},
    this.atualizadoEm,
  });

  final String isbn;
  final String titulo;
  final List<Autor> autores;
  final List<Genero> generos;
  final String? descricao;

  /// Caminho da capa no bucket `capas` do Storage (BD6).
  final String? capaPath;

  /// Fonte de cada campo (ex.: titulo → "Google Books"). Um campo que não está
  /// aqui foi escrito à mão: origem "Bibliotecário" (RN-07.3).
  final Map<CampoLivro, String> origens;

  /// Versão do livro no servidor: a atualização só é aceite se ainda for esta (RN-08.6).
  final DateTime? atualizadoEm;

  @override
  List<Object?> get props =>
      [isbn, titulo, autores, generos, descricao, capaPath, origens, atualizadoEm];
}
