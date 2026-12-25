import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';

/// Converte a resposta da Edge Function `obter-dados-isbn` em DadosIsbn.
/// Devolve a própria entidade: o Equatable só considera iguais objetos da mesma classe.
abstract final class DadosIsbnModel {
  static DadosIsbn fromJson(Map<String, dynamic> json) {
    final campos = (json['campos'] as Map<String, dynamic>?) ?? const {};

    List<OpcaoCampo<String>> textos(String campo) => [
          for (final o in (campos[campo] as List? ?? const []))
            OpcaoCampo<String>(
              valor: (o as Map<String, dynamic>)['valor'] as String,
              fontes: _fontes(o),
            ),
        ];

    return DadosIsbn(
      isbn: json['isbn'] as String,
      encontrado: json['encontrado'] as bool? ?? false,
      titulos: textos('titulo'),
      autores: [
        for (final o in (campos['autores'] as List? ?? const []))
          OpcaoCampo<List<String>>(
            valor: [for (final a in (o as Map<String, dynamic>)['valor'] as List) a as String],
            fontes: _fontes(o),
          ),
      ],
      descricoes: textos('descricao'),
      capas: textos('capa'),
      indisponiveis: [for (final f in (json['indisponiveis'] as List? ?? const [])) f as String],
      obtidoEm: DateTime.parse(json['obtidoEm'] as String),
    );
  }

  static List<String> _fontes(Map<String, dynamic> opcao) =>
      [for (final f in opcao['fontes'] as List) f as String];
}
