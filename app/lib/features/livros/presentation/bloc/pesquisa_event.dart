part of 'pesquisa_bloc.dart';

sealed class PesquisaEvent extends Equatable {
  const PesquisaEvent();

  @override
  List<Object?> get props => [];
}

/// O ecrã abriu: carrega os géneros para o filtro e mostra o catálogo.
final class PesquisaIniciada extends PesquisaEvent {
  const PesquisaIniciada();
}

/// O utilizador pesquisou (texto e/ou género). [generoId] null = todos os géneros.
final class PesquisaPedida extends PesquisaEvent {
  const PesquisaPedida({this.texto = '', this.generoId});

  final String texto;
  final int? generoId;

  @override
  List<Object?> get props => [texto, generoId];
}

/// A lista chegou ao fim: carrega a página seguinte (CA-11.5).
final class PesquisaMaisPedida extends PesquisaEvent {
  const PesquisaMaisPedida();
}
