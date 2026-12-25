import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_ja_existe.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';
import 'package:biblioteca/features/livros/domain/usecases/registar_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/sugerir_autores.dart';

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
    required this.sugerirAutores,
  }) : super(const LivroFormState()) {
    on<LivroFormIniciado>(_onIniciado);
    on<LivroFormIsbnSubmetido>(_onIsbnSubmetido);
    on<LivroFormSubmetido>(_onSubmetido);
    on<LivroFormAutorEscrito>(_onAutorEscrito);
  }

  final ObterGeneros obterGeneros;
  final ObterDadosIsbn obterDadosIsbn;
  final RegistarLivro registarLivro;
  final SugerirAutores sugerirAutores;

  /// Cada nome escrito tem um número: uma resposta antiga que chegue depois é ignorada.
  int _pedidoAutor = 0;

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
      emit(state.copyWith(estado: LivroFormEstado.pronto, dadosIsbn: dados, aviso: dados.aviso));
    } catch (e) {
      emit(state.copyWith(estado: LivroFormEstado.pronto, aviso: _mensagem(e)));
    }
  }

  static const naoEncontrado = DadosIsbn.naoEncontrado;

  /// RN-07.5: enquanto o bibliotecário escreve um autor (ou escolhe um das fontes),
  /// mostra os que já existem com um nome parecido. Sem sugestões, não há erro.
  Future<void> _onAutorEscrito(LivroFormAutorEscrito event, Emitter<LivroFormState> emit) async {
    final pedido = ++_pedidoAutor;
    try {
      final sugestoes = await sugerirAutores(event.nome);
      if (pedido != _pedidoAutor) return;
      emit(state.copyWith(sugestoesAutores: sugestoes));
    } catch (_) {
      if (pedido != _pedidoAutor) return;
      emit(state.copyWith(sugestoesAutores: const []));
    }
  }

  Future<void> _onSubmetido(LivroFormSubmetido event, Emitter<LivroFormState> emit) async {
    if (state.estado == LivroFormEstado.aEnviar) return; // evita guardar duas vezes

    emit(state.copyWith(estado: LivroFormEstado.aEnviar, mensagemErro: null, isbnExistente: null));
    try {
      final livro = await registarLivro(event.livro);
      emit(state.copyWith(estado: LivroFormEstado.registado, livroRegistado: livro));
    } on LivroJaExiste catch (e) {
      // CA-06.4: o ecrã mostra o botão para abrir o livro que já existe
      emit(state.copyWith(
        estado: LivroFormEstado.falhou,
        mensagemErro: e.mensagem,
        isbnExistente: e.isbn,
      ));
    } catch (e) {
      emit(state.copyWith(estado: LivroFormEstado.falhou, mensagemErro: _mensagem(e)));
    }
  }

  /// Só mostra mensagens para o utilizador, nunca erros técnicos (RNF-U05).
  String _mensagem(Object erro) =>
      erro is Failure ? erro.mensagem : Failure.inesperado.mensagem;
}
