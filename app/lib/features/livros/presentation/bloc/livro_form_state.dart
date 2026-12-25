part of 'livro_form_bloc.dart';

enum LivroFormEstado { inicial, aCarregarGeneros, pronto, aEnviar, registado, falhou }

final class LivroFormState extends Equatable {
  const LivroFormState({
    this.estado = LivroFormEstado.inicial,
    this.generos = const [],
    this.mensagemErro,
    this.livroRegistado,
  });

  final LivroFormEstado estado;
  final List<Genero> generos;

  /// Mensagem a mostrar quando [estado] é [LivroFormEstado.falhou].
  final String? mensagemErro;

  /// O livro guardado, quando [estado] é [LivroFormEstado.registado].
  final Livro? livroRegistado;

  static const _manter = Object();

  /// [mensagemErro] e [livroRegistado] podem ser postos a null de propósito.
  LivroFormState copyWith({
    LivroFormEstado? estado,
    List<Genero>? generos,
    Object? mensagemErro = _manter,
    Object? livroRegistado = _manter,
  }) {
    return LivroFormState(
      estado: estado ?? this.estado,
      generos: generos ?? this.generos,
      mensagemErro: identical(mensagemErro, _manter) ? this.mensagemErro : mensagemErro as String?,
      livroRegistado:
          identical(livroRegistado, _manter) ? this.livroRegistado : livroRegistado as Livro?,
    );
  }

  @override
  List<Object?> get props => [estado, generos, mensagemErro, livroRegistado];
}
