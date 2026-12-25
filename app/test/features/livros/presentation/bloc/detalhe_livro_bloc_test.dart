import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/detalhe_livro_usecases.dart';
import 'package:biblioteca/features/livros/presentation/bloc/detalhe_livro_bloc.dart';

class MockObterDetalheLivro extends Mock implements ObterDetalheLivro {}

class MockObservarDisponiveis extends Mock implements ObservarDisponiveis {}

void main() {
  late MockObterDetalheLivro obter;
  late MockObservarDisponiveis observar;
  late StreamController<int> realtime;

  const livro = Livro(isbn: '9780306406157', titulo: 'T', autores: [], generos: []);
  const detalhe = DetalheLivro(livro: livro, disponiveis: 2);

  setUp(() {
    obter = MockObterDetalheLivro();
    observar = MockObservarDisponiveis();
    realtime = StreamController<int>();
    when(() => observar(any())).thenAnswer((_) => realtime.stream);
  });

  // sem await: um StreamController que ninguém ouviu só termina o close() quando alguém o ouve
  tearDown(() => unawaited(realtime.close()));

  DetalheLivroBloc criar() => DetalheLivroBloc(obterDetalhe: obter, observarDisponiveis: observar);

  blocTest<DetalheLivroBloc, DetalheLivroState>(
    'carrega o detalhe e atualiza os disponíveis pelo Realtime',
    setUp: () => when(() => obter(any())).thenAnswer((_) async => detalhe),
    build: criar,
    act: (bloc) async {
      bloc.add(const DetalheLivroPedido('0-306-40615-2'));
      await Future<void>.delayed(Duration.zero);
      realtime.add(1); // alguém requisitou um exemplar
      await Future<void>.delayed(Duration.zero);
      realtime.add(0);
    },
    expect: () => const [
      DetalheLivroState(estado: DetalheLivroEstado.aCarregar),
      DetalheLivroState(estado: DetalheLivroEstado.pronto, detalhe: detalhe),
      DetalheLivroState(
        estado: DetalheLivroEstado.pronto,
        detalhe: DetalheLivro(livro: livro, disponiveis: 1),
      ),
      DetalheLivroState(
        estado: DetalheLivroEstado.pronto,
        detalhe: DetalheLivro(livro: livro, disponiveis: 0),
      ),
    ],
    verify: (_) => verify(() => observar('9780306406157')).called(1),
  );

  blocTest<DetalheLivroBloc, DetalheLivroState>(
    'CA-10.5: livro não encontrado',
    setUp: () => when(() => obter(any())).thenThrow(ObterDetalheLivro.naoEncontrado),
    build: criar,
    act: (bloc) => bloc.add(const DetalheLivroPedido('9780306406157')),
    expect: () => const [
      DetalheLivroState(estado: DetalheLivroEstado.aCarregar),
      DetalheLivroState(
        estado: DetalheLivroEstado.naoEncontrado,
        mensagemErro: 'Livro não encontrado',
      ),
    ],
    verify: (_) => verifyNever(() => observar(any())),
  );

  blocTest<DetalheLivroBloc, DetalheLivroState>(
    'sem rede: mensagem de rede',
    setUp: () => when(() => obter(any())).thenThrow(Failure.semRede),
    build: criar,
    act: (bloc) => bloc.add(const DetalheLivroPedido('9780306406157')),
    expect: () => [
      const DetalheLivroState(estado: DetalheLivroEstado.aCarregar),
      DetalheLivroState(estado: DetalheLivroEstado.falhou, mensagemErro: Failure.semRede.mensagem),
    ],
  );

  blocTest<DetalheLivroBloc, DetalheLivroState>(
    'se o Realtime falhar, o detalhe continua no ecrã',
    setUp: () => when(() => obter(any())).thenAnswer((_) async => detalhe),
    build: criar,
    act: (bloc) async {
      bloc.add(const DetalheLivroPedido('9780306406157'));
      await Future<void>.delayed(Duration.zero);
      realtime.addError(Exception('canal fechado'));
    },
    expect: () => const [
      DetalheLivroState(estado: DetalheLivroEstado.aCarregar),
      DetalheLivroState(estado: DetalheLivroEstado.pronto, detalhe: detalhe),
    ],
  );
}
