import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';
import 'package:biblioteca/features/livros/domain/usecases/gerir_exemplares.dart';

part 'exemplares_event.dart';
part 'exemplares_state.dart';

/// Bloc da gestão dos exemplares de um livro (US9), só para o bibliotecário.
///
/// Depois de cada alteração volta a ler a lista, porque é o servidor que gera
/// os códigos e decide os estados.
class ExemplaresBloc extends Bloc<ExemplaresEvent, ExemplaresState> {
  ExemplaresBloc({
    required this.obterExemplares,
    required this.registarExemplar,
    required this.retirarExemplar,
    required this.reporExemplar,
  }) : super(const ExemplaresState()) {
    on<ExemplaresPedidos>(_onPedidos);
    on<ExemplarAdicionado>(_onAdicionado);
    on<ExemplarRetirado>(_onRetirado);
    on<ExemplarReposto>(_onReposto);
  }

  final ObterExemplares obterExemplares;
  final RegistarExemplar registarExemplar;
  final RetirarExemplar retirarExemplar;
  final ReporExemplar reporExemplar;

  Future<void> _onPedidos(ExemplaresPedidos event, Emitter<ExemplaresState> emit) async {
    emit(state.copyWith(
      estado: ExemplaresEstado.aCarregar,
      isbn: event.isbn,
      mensagemErro: null,
      aviso: null,
    ));
    try {
      final exemplares = await obterExemplares(event.isbn);
      emit(state.copyWith(estado: ExemplaresEstado.pronto, exemplares: exemplares));
    } catch (e) {
      emit(state.copyWith(estado: ExemplaresEstado.falhou, mensagemErro: _mensagem(e)));
    }
  }

  Future<void> _onAdicionado(ExemplarAdicionado event, Emitter<ExemplaresState> emit) =>
      _alterar(emit, () async {
        final codigo = await registarExemplar(state.isbn, event.conservacao);
        return 'Exemplar $codigo registado.';
      });

  Future<void> _onRetirado(ExemplarRetirado event, Emitter<ExemplaresState> emit) =>
      _alterar(emit, () async {
        final reservas = await retirarExemplar(event.codigo, event.motivo);
        return switch (reservas) {
          0 => 'Exemplar retirado de circulação.',
          1 => '1 reserva em espera sem exemplares em circulação', // CA-09.9
          _ => '$reservas reservas em espera sem exemplares em circulação',
        };
      });

  Future<void> _onReposto(ExemplarReposto event, Emitter<ExemplaresState> emit) =>
      _alterar(emit, () async {
        await reporExemplar(event.codigo, event.conservacao);
        return 'Exemplar de volta a circulação.';
      });

  /// Faz a alteração, volta a ler a lista e mostra o [aviso] que a alteração devolve.
  Future<void> _alterar(Emitter<ExemplaresState> emit, Future<String> Function() alteracao) async {
    if (state.estado == ExemplaresEstado.aGuardar || state.isbn.isEmpty) return;

    emit(state.copyWith(estado: ExemplaresEstado.aGuardar, mensagemErro: null, aviso: null));
    try {
      final aviso = await alteracao();
      final exemplares = await obterExemplares(state.isbn);
      emit(state.copyWith(estado: ExemplaresEstado.pronto, exemplares: exemplares, aviso: aviso));
    } catch (e) {
      // a lista que já estava no ecrã fica
      emit(state.copyWith(estado: ExemplaresEstado.falhou, mensagemErro: _mensagem(e)));
    }
  }

  String _mensagem(Object erro) =>
      erro is Failure ? erro.mensagem : Failure.inesperado.mensagem;
}
