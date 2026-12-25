import 'package:biblioteca/core/error/failure.dart';

/// O ISBN já pertence a outro livro: diz qual é, para o bibliotecário o abrir (CA-06.4).
class LivroJaExiste extends Failure {
  LivroJaExiste({required this.isbn, required this.titulo})
      : super('Já existe um livro com este ISBN: "$titulo".');

  final String isbn;
  final String titulo;

  @override
  List<Object?> get props => [mensagem, isbn];
}
