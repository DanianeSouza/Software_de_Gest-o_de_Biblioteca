import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';
import 'package:biblioteca/features/livros/domain/usecases/registar_livro.dart';

part 'livro_form_event.dart';
part 'livro_form_state.dart';

/// Bloc do formulário "Registar livro" (US6).
///
/// Carrega os géneros quando o formulário abre, consulta as fontes pelo ISBN
/// (US7) e envia o livro.
/// Os campos de texto ficam no ecrã; aqui só entram quando se carrega em Guardar.
class LivroFormBloc extends Bloc<LivroFormEvent, LivroFormState> {
  LivroFormBloc({
    required this.obterGeneros,
    required this.obterDadosIsbn,
    required this.registarLivro,
  }) : super(const LivroFormState()) {
    on<LivroFormIniciado>(_onIniciado);
    on<LivroFormIsbnSubmetido>(_onIsbnSubmetido);
    on<LivroFormSubmetido>(_onSubmetido);
  }

  final ObterGeneros obterGeneros;
  final ObterDadosIsbn obterDadosIsbn;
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

  /// Os campos ficam sempre editáveis: um aviso nunca impede o registo (RNF-R04).
  Future<void> _onIsbnSubmetido(
    LivroFormIsbnSubmetido event,
    Emitter<LivroFormState> emit,
  ) async {
    if (state.estado == LivroFormEstado.aEnviar) return;

    emit(state.copyWith(
      estado: LivroFormEstado.aConsultarIsbn,
      dadosIsbn: null,
      aviso: null,
      mensagemErro: null,
    ));
    try {
      final dados = await obterDadosIsbn(event.isbn);
      emit(state.copyWith(estado: LivroFormEstado.pronto, dadosIsbn: dados, aviso: _aviso(dados)));
    } catch (e) {
      emit(state.copyWith(estado: LivroFormEstado.pronto, aviso: _mensagem(e)));
    }
  }

  static const naoEncontrado = 'Livro não encontrado nas fontes. Preencha os dados à mão.';

  /// CA-07.5: nenhuma fonte conhece o ISBN · CA-07.4: "Google Books indisponível".
  String? _aviso(DadosIsbn dados) {
    if (!dados.encontrado) return naoEncontrado;
    final falharam = dados.indisponiveis;
    if (falharam.isEmpty) return null;
    return falharam.length == 1
        ? '${falharam.single} indisponível'
        : '${falharam.join(' e ')} indisponíveis';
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
