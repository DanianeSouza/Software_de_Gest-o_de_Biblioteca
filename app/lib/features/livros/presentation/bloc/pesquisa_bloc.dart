import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';
import 'package:biblioteca/features/livros/domain/entities/resultado_pesquisa.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';
import 'package:biblioteca/features/livros/domain/usecases/pesquisar_livros.dart';

part 'pesquisa_event.dart';
part 'pesquisa_state.dart';

/// Bloc da pesquisa do catálogo (US11).
///
/// Mostra o catálogo quando abre, pesquisa por texto e/ou género e carrega
/// a página seguinte ao descer (CA-11.5).
class PesquisaBloc extends Bloc<PesquisaEvent, PesquisaState> {
  PesquisaBloc({required this.pesquisarLivros, required this.obterGeneros})
      : super(const PesquisaState()) {
    on<PesquisaIniciada>(_onIniciada);
    on<PesquisaPedida>(_onPedida);
    on<PesquisaMaisPedida>(_onMaisPedida);
  }

  final PesquisarLivros pesquisarLivros;
  final ObterGeneros obterGeneros;

  static const nenhumLivro = 'Nenhum livro encontrado';

  /// Cada pesquisa nova tem um número: uma resposta antiga que chegue depois é ignorada.
  int _pedido = 0;

  Future<void> _onIniciada(PesquisaIniciada event, Emitter<PesquisaState> emit) async {
    try {
      emit(state.copyWith(generos: await obterGeneros()));
    } catch (_) {
      // sem géneros a pesquisa continua a funcionar, só sem o filtro
    }
    await _pesquisar(emit, texto: '', generoId: null);
  }

  Future<void> _onPedida(PesquisaPedida event, Emitter<PesquisaState> emit) =>
      _pesquisar(emit, texto: event.texto, generoId: event.generoId);

  Future<void> _pesquisar(
    Emitter<PesquisaState> emit, {
    required String texto,
    required int? generoId,
  }) async {
    final pedido = ++_pedido;
    emit(state.copyWith(
      estado: PesquisaEstado.aPesquisar,
      texto: texto,
      generoId: generoId,
      livros: const [],
      temMais: false,
      pagina: 0,
      mensagemErro: null,
      isbnDetalhe: null,
      copiaDe: null,
    ));

    try {
      final resultado = await pesquisarLivros(texto: texto, generoId: generoId);
      if (pedido != _pedido) return;

      switch (resultado) {
        case IsbnPesquisado(:final isbn):
          emit(state.copyWith(estado: PesquisaEstado.abrirDetalhe, isbnDetalhe: isbn));
        case PaginaLivros(:final livros, :final temMais, :final copiaDe):
          emit(state.copyWith(
            estado: livros.isEmpty ? PesquisaEstado.semResultados : PesquisaEstado.resultados,
            livros: livros,
            temMais: temMais,
            copiaDe: copiaDe,
          ));
      }
    } catch (e) {
      if (pedido != _pedido) return;
      emit(state.copyWith(estado: PesquisaEstado.falhou, mensagemErro: _mensagem(e)));
    }
  }

  Future<void> _onMaisPedida(PesquisaMaisPedida event, Emitter<PesquisaState> emit) async {
    if (!state.temMais || state.estado != PesquisaEstado.resultados) return;

    final pedido = _pedido;
    final pagina = state.pagina + 1;
    emit(state.copyWith(estado: PesquisaEstado.aCarregarMais));

    try {
      final resultado = await pesquisarLivros(
        texto: state.texto,
        generoId: state.generoId,
        pagina: pagina,
      );
      if (pedido != _pedido || resultado is! PaginaLivros) return;

      emit(state.copyWith(
        estado: PesquisaEstado.resultados,
        livros: [...state.livros, ...resultado.livros],
        temMais: resultado.temMais,
        pagina: pagina,
        copiaDe: resultado.copiaDe,
      ));
    } catch (e) {
      if (pedido != _pedido) return;
      // os resultados que já estão na lista ficam
      emit(state.copyWith(estado: PesquisaEstado.resultados, mensagemErro: _mensagem(e)));
    }
  }

  String _mensagem(Object erro) =>
      erro is Failure ? erro.mensagem : Failure.inesperado.mensagem;
}
