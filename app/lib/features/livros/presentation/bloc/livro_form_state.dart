part of 'livro_form_bloc.dart';

enum LivroFormEstado {
  inicial,
  aCarregarGeneros,
  aConsultarIsbn,
  pronto,
  aEnviar,
  registado,
  falhou,
}

final class LivroFormState extends Equatable {
  const LivroFormState({
    this.estado = LivroFormEstado.inicial,
    this.generos = const [],
    this.mensagemErro,
    this.livroRegistado,
    this.dadosIsbn,
    this.aviso,
  });

  final LivroFormEstado estado;
  final List<Genero> generos;

  /// Mensagem a mostrar quando [estado] é [LivroFormEstado.falhou].
  final String? mensagemErro;

  /// O livro guardado, quando [estado] é [LivroFormEstado.registado].
  final Livro? livroRegistado;

  /// Valores de cada fonte para o ISBN introduzido, para o bibliotecário escolher.
  final DadosIsbn? dadosIsbn;

  /// Aviso que não impede o registo (ex.: "Google Books indisponível").
  final String? aviso;

  static const _manter = Object();

  /// [mensagemErro], [livroRegistado], [dadosIsbn] e [aviso] podem ser postos a null de propósito.
  LivroFormState copyWith({
    LivroFormEstado? estado,
    List<Genero>? generos,
    Object? mensagemErro = _manter,
    Object? livroRegistado = _manter,
    Object? dadosIsbn = _manter,
    Object? aviso = _manter,
  }) {
    return LivroFormState(
      estado: estado ?? this.estado,
      generos: generos ?? this.generos,
      mensagemErro: identical(mensagemErro, _manter) ? this.mensagemErro : mensagemErro as String?,
      livroRegistado:
          identical(livroRegistado, _manter) ? this.livroRegistado : livroRegistado as Livro?,
      dadosIsbn: identical(dadosIsbn, _manter) ? this.dadosIsbn : dadosIsbn as DadosIsbn?,
      aviso: identical(aviso, _manter) ? this.aviso : aviso as String?,
    );
  }

  @override
  List<Object?> get props => [estado, generos, mensagemErro, livroRegistado, dadosIsbn, aviso];
}
