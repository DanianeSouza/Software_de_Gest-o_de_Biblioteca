import 'package:equatable/equatable.dart';

/// Estado físico do exemplar (RN-09.2, CL-70). [valor] é o que fica na BD.
enum EstadoConservacao {
  novo('novo', 'Novo'),
  bom('bom', 'Bom'),
  razoavel('razoavel', 'Razoável'),
  mau('mau', 'Mau');

  const EstadoConservacao(this.valor, this.rotulo);
  final String valor;
  final String rotulo;

  static EstadoConservacao deValor(String valor) =>
      values.firstWhere((e) => e.valor == valor, orElse: () => bom);
}

/// Onde está o exemplar (RN-09.3, CL-70). O `emprestado` é gerido pelo WP#3.
enum EstadoCirculacao {
  disponivel('disponivel', 'Disponível'),
  emprestado('emprestado', 'Emprestado'),
  foraCirculacao('fora_circulacao', 'Fora de circulação');

  const EstadoCirculacao(this.valor, this.rotulo);
  final String valor;
  final String rotulo;

  static EstadoCirculacao deValor(String valor) =>
      values.firstWhere((e) => e.valor == valor, orElse: () => disponivel);
}

/// Uma cópia física de um livro, com código próprio gerado pelo servidor (RN-09.1).
class Exemplar extends Equatable {
  const Exemplar({
    required this.codigo,
    required this.isbn,
    required this.conservacao,
    required this.circulacao,
    this.motivoRetirada,
  });

  /// Ex.: EX-000123. Não se altera.
  final String codigo;
  final String isbn;
  final EstadoConservacao conservacao;
  final EstadoCirculacao circulacao;

  /// Preenchido quando está fora de circulação.
  final String? motivoRetirada;

  bool get disponivel => circulacao == EstadoCirculacao.disponivel;

  @override
  List<Object?> get props => [codigo, isbn, conservacao, circulacao, motivoRetirada];
}
