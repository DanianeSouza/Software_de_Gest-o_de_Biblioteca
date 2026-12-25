import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';
import 'package:biblioteca/features/livros/domain/usecases/registar_livro.dart';

part 'livro_form_event.dart';
part 'livro_form_state.dart';

/// Bloc do formulário "Registar livro" (US6).
///
/// Carrega os géneros quando o formulário abre e envia o livro.
/// Os campos de texto ficam no ecrã; aqui só entram quando se carrega em Guardar.
class LivroFormBloc extends Bloc<LivroFormEvent, LivroFormState> {
  LivroFormBloc({required this.obterGeneros, required this.registarLivro})
      : super(const LivroFormState()) {
    on<LivroFormIniciado>(_onIniciado);
    on<LivroFormSubmetido>(_onSubmetido);
  }

  final ObterGeneros obterGeneros;
  final RegistarLivro registarLivro;

  Future<void> _onIniciado(LivroFormIniciado event, Emitter<LivroFormState> emit) async {
    emit(state.copyWith(estado: LivroFormEstado.aCarregarGeneros, mensagemErro: null));
    try {
      final generos = await obterGeneros();
      emit(state.copyWith(estado: LivroFormEstado.pronto, generos: generos));
    } catch (e) {
      emit(state.copyWith(estado: LivroFormEstado.falhou, mensagemErro: _mensagem(e)));
    }
  }

  Future<void> _onSubmetido(LivroFormSubmetido event, Emitter<LivroFormState> emit) async {
    if (state.estado == LivroFormEstado.aEnviar) return; // evita guardar duas vezes

    emit(state.copyWith(estado: LivroFormEstado.aEnviar, mensagemErro: null));
    try {
      final livro = await registarLivro(event.livro);
      emit(state.copyWith(estado: LivroFormEstado.registado, livroRegistado: livro));
    } catch (e) {
      emit(state.copyWith(estado: LivroFormEstado.falhou, mensagemErro: _mensagem(e)));
    }
  }

  /// Só mostra mensagens para o utilizador, nunca erros técnicos (RNF-U05).
  String _mensagem(Object erro) =>
      erro is Failure ? erro.mensagem : Failure.inesperado.mensagem;
}
