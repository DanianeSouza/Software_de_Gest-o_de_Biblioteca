import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/atualizar_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/detalhe_livro_usecases.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';

part 'editar_livro_event.dart';
part 'editar_livro_state.dart';

/// Bloc do formulário "Editar livro" (US8), só para o bibliotecário.
///
/// Abre com os dados atuais (e a versão deles). Se outro bibliotecário guardou
/// entretanto, volta a ler o livro e mostra os dados mais recentes (CA-08.8).
class EditarLivroBloc extends Bloc<EditarLivroEvent, EditarLivroState> {
  EditarLivroBloc({
    required this.obterDetalhe,
    required this.obterGeneros,
    required this.atualizarLivro,
    required this.obterDadosIsbn,
  }) : super(const EditarLivroState()) {
    on<EditarLivroIniciado>(_onIniciado);
    on<EditarLivroSubmetido>(_onSubmetido);
    on<EditarLivroFontesPedidas>(_onFontesPedidas);
  }

  final ObterDetalheLivro obterDetalhe;
  final ObterGeneros obterGeneros;
  final AtualizarLivro atualizarLivro;
  final ObterDadosIsbn obterDadosIsbn;

  static const semRedeParaEditar =
      'Sem ligação. Não é possível alterar o livro sem rede.'; // CL-83: sem escritas locais

  Future<void> _onIniciado(EditarLivroIniciado event, Emitter<EditarLivroState> emit) async {
    emit(const EditarLivroState(estado: EditarLivroEstado.aCarregar));
    try {
      final detalhe = await obterDetalhe(event.isbn);
      final generos = await obterGeneros();
      emit(EditarLivroState(
        estado: detalhe.copiaDe == null ? EditarLivroEstado.pronto : EditarLivroEstado.falhou,
        livro: detalhe.livro,
        generos: generos,
        mensagemErro: detalhe.copiaDe == null ? null : semRedeParaEditar,
      ));
    } catch (e) {
      emit(EditarLivroState(estado: EditarLivroEstado.falhou, mensagemErro: _mensagem(e)));
    }
  }

  Future<void> _onSubmetido(EditarLivroSubmetido event, Emitter<EditarLivroState> emit) async {
    final atual = state.livro;
    if (atual == null || state.estado == EditarLivroEstado.aGuardar) return;

    emit(state.copyWith(estado: EditarLivroEstado.aGuardar, mensagemErro: null));
    try {
      final guardado = await atualizarLivro(isbnAtual: atual.isbn, livro: event.livro);
      emit(state.copyWith(estado: EditarLivroEstado.guardado, livro: guardado));
    } on Failure catch (e) {
      if (e == AtualizarLivro.conflito) {
        await _mostrarMaisRecente(emit, atual.isbn, e.mensagem);
      } else {
        emit(state.copyWith(estado: EditarLivroEstado.falhou, mensagemErro: e.mensagem));
      }
    } catch (e) {
      emit(state.copyWith(estado: EditarLivroEstado.falhou, mensagemErro: _mensagem(e)));
    }
  }

  /// CA-08.7: "Atualizar a partir das fontes". Só mostra os valores de cada fonte ao
  /// lado dos atuais; nada muda até o bibliotecário escolher e guardar.
  Future<void> _onFontesPedidas(
    EditarLivroFontesPedidas event,
    Emitter<EditarLivroState> emit,
  ) async {
    final atual = state.livro;
    if (atual == null || state.estado == EditarLivroEstado.aGuardar) return;

    emit(state.copyWith(estado: EditarLivroEstado.aConsultarFontes, dadosIsbn: null, aviso: null));
    try {
      final dados = await obterDadosIsbn(atual.isbn);
      emit(state.copyWith(estado: EditarLivroEstado.pronto, dadosIsbn: dados, aviso: dados.aviso));
    } catch (e) {
      emit(state.copyWith(estado: EditarLivroEstado.pronto, aviso: _mensagem(e)));
    }
  }

  /// CA-08.8: volta a ler o livro e mostra os dados gravados pelo outro bibliotecário.
  Future<void> _mostrarMaisRecente(Emitter<EditarLivroState> emit, String isbn, String aviso) async {
    try {
      final recente = await obterDetalhe(isbn);
      emit(state.copyWith(
        estado: EditarLivroEstado.conflito,
        livro: recente.livro,
        mensagemErro: aviso,
      ));
    } catch (e) {
      emit(state.copyWith(estado: EditarLivroEstado.falhou, mensagemErro: aviso));
    }
  }

  String _mensagem(Object erro) =>
      erro is Failure ? erro.mensagem : Failure.inesperado.mensagem;
}
