import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/detalhe_livro_usecases.dart';

part 'detalhe_livro_event.dart';
part 'detalhe_livro_state.dart';

/// Bloc do detalhe de um livro (US10).
///
/// Depois de carregar, fica a ouvir o Supabase Realtime: quando um exemplar é
/// emprestado, devolvido ou retirado, o nº de disponíveis muda sozinho no ecrã.
class DetalheLivroBloc extends Bloc<DetalheLivroEvent, DetalheLivroState> {
  DetalheLivroBloc({required this.obterDetalhe, required this.observarDisponiveis})
      : super(const DetalheLivroState()) {
    on<DetalheLivroPedido>(_onPedido);
    on<_DisponiveisMudaram>(_onDisponiveisMudaram);
  }

  final ObterDetalheLivro obterDetalhe;
  final ObservarDisponiveis observarDisponiveis;

  StreamSubscription<int>? _aOuvir;

  Future<void> _onPedido(DetalheLivroPedido event, Emitter<DetalheLivroState> emit) async {
    await _aOuvir?.cancel();
    _aOuvir = null;
    emit(const DetalheLivroState(estado: DetalheLivroEstado.aCarregar));

    try {
      final detalhe = await obterDetalhe(event.isbn);
      emit(DetalheLivroState(estado: DetalheLivroEstado.pronto, detalhe: detalhe));

      _aOuvir = observarDisponiveis(detalhe.livro.isbn).listen(
        (n) => add(_DisponiveisMudaram(n)),
        onError: (_) {}, // sem Realtime o detalhe continua a funcionar
      );
    } on Failure catch (e) {
      emit(DetalheLivroState(
        estado: e == ObterDetalheLivro.naoEncontrado
            ? DetalheLivroEstado.naoEncontrado
            : DetalheLivroEstado.falhou,
        mensagemErro: e.mensagem,
      ));
    } catch (_) {
      emit(DetalheLivroState(
        estado: DetalheLivroEstado.falhou,
        mensagemErro: Failure.inesperado.mensagem,
      ));
    }
  }

  void _onDisponiveisMudaram(_DisponiveisMudaram event, Emitter<DetalheLivroState> emit) {
    final detalhe = state.detalhe;
    if (detalhe == null) return;
    emit(DetalheLivroState(
      estado: state.estado,
      detalhe: detalhe.copyWith(disponiveis: event.disponiveis),
    ));
  }

  @override
  Future<void> close() async {
    await _aOuvir?.cancel();
    return super.close();
  }
}
