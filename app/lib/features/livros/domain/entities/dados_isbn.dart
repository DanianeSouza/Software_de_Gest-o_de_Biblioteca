import 'package:equatable/equatable.dart';

/// Um valor possível para um campo e as fontes que o deram (ex.: ["Google Books"]).
class OpcaoCampo<T> extends Equatable {
  const OpcaoCampo({required this.valor, required this.fontes});

  final T valor;
  final List<String> fontes;

  @override
  List<Object?> get props => [valor, fontes];
}

/// O que as fontes bibliográficas sabem sobre um ISBN, campo a campo (US7, UC11).
/// O bibliotecário escolhe uma opção de cada campo ou escreve outro valor (RN-07.2).
class DadosIsbn extends Equatable {
  const DadosIsbn({
    required this.isbn,
    required this.encontrado,
    this.titulos = const [],
    this.autores = const [],
    this.descricoes = const [],
    this.capas = const [],
    this.indisponiveis = const [],
    required this.obtidoEm,
  });

  final String isbn;

  /// `false` quando nenhuma fonte conhece o ISBN (CA-07.5).
  final bool encontrado;

  final List<OpcaoCampo<String>> titulos;
  final List<OpcaoCampo<List<String>>> autores;
  final List<OpcaoCampo<String>> descricoes;

  /// URLs das capas.
  final List<OpcaoCampo<String>> capas;

  /// Fontes que não responderam (CA-07.4).
  final List<String> indisponiveis;

  final DateTime obtidoEm;

  static const naoEncontrado = 'Livro não encontrado nas fontes. Preencha os dados à mão.';

  /// O aviso a mostrar, que nunca impede o registo (RNF-R04):
  /// CA-07.5 nenhuma fonte conhece o ISBN · CA-07.4 "Google Books indisponível".
  String? get aviso {
    if (!encontrado) return naoEncontrado;
    if (indisponiveis.isEmpty) return null;
    return indisponiveis.length == 1
        ? '${indisponiveis.single} indisponível'
        : '${indisponiveis.join(' e ')} indisponíveis';
  }

  @override
  List<Object?> get props =>
      [isbn, encontrado, titulos, autores, descricoes, capas, indisponiveis, obtidoEm];
}
