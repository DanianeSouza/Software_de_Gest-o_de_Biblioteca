import 'package:equatable/equatable.dart';

/// Género literário (ex.: Romance, Policial). Um livro tem um ou mais (CL-24).
class Genero extends Equatable {
  const Genero({required this.id, required this.nome});

  final int id;
  final String nome;

  @override
  List<Object?> get props => [id, nome];
}
