import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/atualizar_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/detalhe_livro_usecases.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';
import 'package:biblioteca/features/livros/presentation/bloc/editar_livro_bloc.dart';

class MockObterDetalheLivro extends Mock implements ObterDetalheLivro {}

class MockObterGeneros extends Mock implements ObterGeneros {}

class MockAtualizarLivro extends Mock implements AtualizarLivro {}

class MockObterDadosIsbn extends Mock implements ObterDadosIsbn {}

void main() {
  late MockObterDetalheLivro obterDetalhe;
  late MockObterGeneros obterGeneros;
  late MockAtualizarLivro atualizar;
  late MockObterDadosIsbn obterDadosIsbn;

  const generos = [Genero(id: 1, nome: 'Romance')];
  final v1 = DateTime.utc(2026, 12, 25, 20);
  final v2 = DateTime.utc(2026, 12, 25, 21);
  Livro livro(String titulo, DateTime versao) => Livro(
        isbn: '9780306406157',
        titulo: titulo,
        autores: const [Autor(id: 1, nome: 'Ana')],
        generos: generos,
        atualizadoEm: versao,
      );

  setUpAll(() => registerFallbackValue(livro('x', DateTime(2026))));
  setUp(() {
    obterDetalhe = MockObterDetalheLivro();
    obterGeneros = MockObterGeneros();
    atualizar = MockAtualizarLivro();
    obterDadosIsbn = MockObterDadosIsbn();
    when(() => obterGeneros()).thenAnswer((_) async => generos);
  });

  EditarLivroBloc criar() => EditarLivroBloc(
        obterDetalhe: obterDetalhe,
        obterGeneros: obterGeneros,
        atualizarLivro: atualizar,
        obterDadosIsbn: obterDadosIsbn,
      );

  EditarLivroState pronto(Livro l) =>
      EditarLivroState(estado: EditarLivroEstado.pronto, livro: l, generos: generos);

  blocTest<EditarLivroBloc, EditarLivroState>(
    'abre com os dados atuais e os géneros',
    setUp: () => when(() => obterDetalhe(any()))
        .thenAnswer((_) async => DetalheLivro(livro: livro('Antigo', v1), disponiveis: 1)),
    build: criar,
    act: (bloc) => bloc.add(const EditarLivroIniciado('9780306406157')),
    expect: () => [
      const EditarLivroState(estado: EditarLivroEstado.aCarregar),
      pronto(livro('Antigo', v1)),
    ],
  );

  blocTest<EditarLivroBloc, EditarLivroState>(
    'sem rede (só há a cópia local): não deixa editar',
    setUp: () => when(() => obterDetalhe(any())).thenAnswer(
      (_) async => DetalheLivro(livro: livro('Antigo', v1), disponiveis: 1, copiaDe: DateTime(2026)),
    ),
    build: criar,
    act: (bloc) => bloc.add(const EditarLivroIniciado('9780306406157')),
    expect: () => [
      const EditarLivroState(estado: EditarLivroEstado.aCarregar),
      EditarLivroState(
        estado: EditarLivroEstado.falhou,
        livro: livro('Antigo', v1),
        generos: generos,
        mensagemErro: EditarLivroBloc.semRedeParaEditar,
      ),
    ],
  );

  blocTest<EditarLivroBloc, EditarLivroState>(
    'CA-08.1: guarda e fica com a versão nova',
    setUp: () => when(() => atualizar(isbnAtual: any(named: 'isbnAtual'), livro: any(named: 'livro')))
        .thenAnswer((_) async => livro('Novo', v2)),
    build: criar,
    seed: () => pronto(livro('Antigo', v1)),
    act: (bloc) => bloc.add(EditarLivroSubmetido(livro('Novo', v1))),
    expect: () => [
      EditarLivroState(estado: EditarLivroEstado.aGuardar, livro: livro('Antigo', v1), generos: generos),
      EditarLivroState(estado: EditarLivroEstado.guardado, livro: livro('Novo', v2), generos: generos),
    ],
    verify: (_) => verify(
      () => atualizar(isbnAtual: '9780306406157', livro: livro('Novo', v1)),
    ).called(1),
  );

  blocTest<EditarLivroBloc, EditarLivroState>(
    'CA-08.8: outro bibliotecário guardou primeiro — mostra os dados mais recentes',
    setUp: () {
      when(() => atualizar(isbnAtual: any(named: 'isbnAtual'), livro: any(named: 'livro')))
          .thenThrow(AtualizarLivro.conflito);
      when(() => obterDetalhe(any()))
          .thenAnswer((_) async => DetalheLivro(livro: livro('Do colega', v2), disponiveis: 1));
    },
    build: criar,
    seed: () => pronto(livro('Antigo', v1)),
    act: (bloc) => bloc.add(EditarLivroSubmetido(livro('Meu', v1))),
    expect: () => [
      EditarLivroState(estado: EditarLivroEstado.aGuardar, livro: livro('Antigo', v1), generos: generos),
      EditarLivroState(
        estado: EditarLivroEstado.conflito,
        livro: livro('Do colega', v2),
        generos: generos,
        mensagemErro: AtualizarLivro.conflito.mensagem,
      ),
    ],
  );

  blocTest<EditarLivroBloc, EditarLivroState>(
    'CA-08.7: mostra os valores das fontes sem mudar o livro',
    setUp: () => when(() => obterDadosIsbn(any())).thenAnswer(
      (_) async => DadosIsbn(
        isbn: '9780306406157',
        encontrado: true,
        descricoes: const [OpcaoCampo(valor: 'Descrição nova', fontes: ['Open Library'])],
        indisponiveis: const ['Google Books'],
        obtidoEm: DateTime(2026),
      ),
    ),
    build: criar,
    seed: () => pronto(livro('Antigo', v1)),
    act: (bloc) => bloc.add(const EditarLivroFontesPedidas()),
    expect: () => [
      EditarLivroState(
        estado: EditarLivroEstado.aConsultarFontes,
        livro: livro('Antigo', v1),
        generos: generos,
      ),
      EditarLivroState(
        estado: EditarLivroEstado.pronto,
        livro: livro('Antigo', v1),
        generos: generos,
        dadosIsbn: DadosIsbn(
          isbn: '9780306406157',
          encontrado: true,
          descricoes: const [OpcaoCampo(valor: 'Descrição nova', fontes: ['Open Library'])],
          indisponiveis: const ['Google Books'],
          obtidoEm: DateTime(2026),
        ),
        aviso: 'Google Books indisponível',
      ),
    ],
    verify: (_) => verifyNever(
      () => atualizar(isbnAtual: any(named: 'isbnAtual'), livro: any(named: 'livro')),
    ),
  );

  blocTest<EditarLivroBloc, EditarLivroState>(
    'outro erro: mostra a mensagem e os dados ficam',
    setUp: () => when(() => atualizar(isbnAtual: any(named: 'isbnAtual'), livro: any(named: 'livro')))
        .thenThrow(const Failure('Já existe um livro com este ISBN.')),
    build: criar,
    seed: () => pronto(livro('Antigo', v1)),
    act: (bloc) => bloc.add(EditarLivroSubmetido(livro('Novo', v1))),
    expect: () => [
      EditarLivroState(estado: EditarLivroEstado.aGuardar, livro: livro('Antigo', v1), generos: generos),
      EditarLivroState(
        estado: EditarLivroEstado.falhou,
        livro: livro('Antigo', v1),
        generos: generos,
        mensagemErro: 'Já existe um livro com este ISBN.',
      ),
    ],
  );
}
