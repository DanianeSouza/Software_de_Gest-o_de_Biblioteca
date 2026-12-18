import 'package:equatable/equatable.dart';

/// Erro já traduzido para uma mensagem que o utilizador percebe (RNF-U05).
///
/// Os repositórios (camada data) apanham as exceções do Supabase e lançam um
/// [Failure]; os Blocs mostram [mensagem]. Nunca se mostram erros técnicos.
class Failure extends Equatable implements Exception {
  const Failure(this.mensagem);

  final String mensagem;

  static const semRede =
      Failure('Sem ligação à internet. Verifique a rede e tente de novo.');
  static const inesperado =
      Failure('Ocorreu um erro. Tente de novo dentro de momentos.');

  @override
  List<Object?> get props => [mensagem];

  @override
  String toString() => mensagem;
}
