import 'package:biblioteca/features/livros/domain/entities/genero.dart';

/// Converte uma linha da tabela `generos` em Genero.
/// Devolve a própria entidade: o Equatable só considera iguais objetos da mesma classe.
abstract final class GeneroModel {
  static Genero fromJson(Map<String, dynamic> json) => Genero(
        id: (json['id'] as num).toInt(),
        nome: json['nome'] as String,
      );
}
