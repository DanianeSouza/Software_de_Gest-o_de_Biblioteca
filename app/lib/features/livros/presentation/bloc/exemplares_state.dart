part of 'exemplares_bloc.dart';

enum ExemplaresEstado { inicial, aCarregar, pronto, aGuardar, falhou }

final class ExemplaresState extends Equatable {
  const ExemplaresState({
    this.estado = ExemplaresEstado.inicial,
    this.isbn = '',
    this.exemplares = const [],
    this.mensagemErro,
    this.aviso,
  });

  final ExemplaresEstado estado;
  final String isbn;
  final List<Exemplar> exemplares;
  final String? mensagemErro;

  /// Confirmação ou aviso depois de uma alteração (ex.: "Exemplar EX-000123 registado.").
  final String? aviso;

  /// Quantos contam como disponíveis no detalhe (CA-09.3).
  int get disponiveis => exemplares.where((e) => e.disponivel).length;

  static const _manter = Object();

  /// [mensagemErro] e [aviso] podem ser postos a null de propósito.
  ExemplaresState copyWith({
    ExemplaresEstado? estado,
    String? isbn,
    List<Exemplar>? exemplares,
    Object? mensagemErro = _manter,
    Object? aviso = _manter,
  }) {
    return ExemplaresState(
      estado: estado ?? this.estado,
      isbn: isbn ?? this.isbn,
      exemplares: exemplares ?? this.exemplares,
      mensagemErro: identical(mensagemErro, _manter) ? this.mensagemErro : mensagemErro as String?,
      aviso: identical(aviso, _manter) ? this.aviso : aviso as String?,
    );
  }

  @override
  List<Object?> get props => [estado, isbn, exemplares, mensagemErro, aviso];
}
