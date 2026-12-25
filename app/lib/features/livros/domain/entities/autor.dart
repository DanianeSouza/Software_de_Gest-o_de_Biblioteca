import 'package:equatable/equatable.dart';

/// Autor de um livro. O [id] é null quando o autor ainda não existe na base de
/// dados (é criado ao registar o livro).
class Autor extends Equatable {
  const Autor({this.id, required this.nome});

  final int? id;
  final String nome;

  @override
  List<Object?> get props => [id, nome];
}
