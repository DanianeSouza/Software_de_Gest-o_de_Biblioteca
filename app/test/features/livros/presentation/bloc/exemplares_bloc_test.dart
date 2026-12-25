import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';
import 'package:biblioteca/features/livros/domain/usecases/gerir_exemplares.dart';
import 'package:biblioteca/features/livros/presentation/bloc/exemplares_bloc.dart';

class MockObterExemplares extends Mock implements ObterExemplares {}

class MockRegistarExemplar extends Mock implements RegistarExemplar {}

class MockRetirarExemplar extends Mock implements RetirarExemplar {}

class MockReporExemplar extends Mock implements ReporExemplar {}

void main() {
  late MockObterExemplares obter;
  late MockRegistarExemplar registar;
  late MockRetirarExemplar retirar;
  late MockReporExemplar repor;

  const isbn = '9789722525756';
  const ex1 = Exemplar(
    codigo: 'EX-000001',
    isbn: isbn,
    conservacao: EstadoConservacao.bom,
    circulacao: EstadoCirculacao.disponivel,
  );
  const ex1Fora = Exemplar(
    codigo: 'EX-000001',
    isbn: isbn,
    conservacao: EstadoConservacao.bom,
    circulacao: EstadoCirculacao.foraCirculacao,
    motivoRetirada: 'Molhado',
  );
  const ex2 = Exemplar(
    codigo: 'EX-000002',
    isbn: isbn,
    conservacao: EstadoConservacao.novo,
    circulacao: EstadoCirculacao.disponivel,
  );
  const pronto = ExemplaresState(estado: ExemplaresEstado.pronto, isbn: isbn, exemplares: [ex1]);
  const aGuardar = ExemplaresState(estado: ExemplaresEstado.aGuardar, isbn: isbn, exemplares: [ex1]);

  setUpAll(() => registerFallbackValue(EstadoConservacao.bom));
  setUp(() {
    obter = MockObterExemplares();
    registar = MockRegistarExemplar();
    retirar = MockRetirarExemplar();
    repor = MockReporExemplar();
  });

  ExemplaresBloc criar() => ExemplaresBloc(
        obterExemplares: obter,
        registarExemplar: registar,
        retirarExemplar: retirar,
        reporExemplar: repor,
      );

  blocTest<ExemplaresBloc, ExemplaresState>(
    'carrega os exemplares do livro',
    setUp: () => when(() => obter(isbn)).thenAnswer((_) async => [ex1]),
    build: criar,
    act: (bloc) => bloc.add(const ExemplaresPedidos(isbn)),
    expect: () => const [ExemplaresState(estado: ExemplaresEstado.aCarregar, isbn: isbn), pronto],
  );

  blocTest<ExemplaresBloc, ExemplaresState>(
    'CA-09.1: regista e mostra o código gerado',
    setUp: () {
      when(() => registar(isbn, EstadoConservacao.novo)).thenAnswer((_) async => 'EX-000002');
      when(() => obter(isbn)).thenAnswer((_) async => [ex1, ex2]);
    },
    build: criar,
    seed: () => pronto,
    act: (bloc) => bloc.add(const ExemplarAdicionado(EstadoConservacao.novo)),
    expect: () => const [
      aGuardar,
      ExemplaresState(
        estado: ExemplaresEstado.pronto,
        isbn: isbn,
        exemplares: [ex1, ex2],
        aviso: 'Exemplar EX-000002 registado.',
      ),
    ],
  );

  blocTest<ExemplaresBloc, ExemplaresState>(
    'CA-09.3: retira de circulação e deixa de contar como disponível',
    setUp: () {
      when(() => retirar('EX-000001', 'Molhado')).thenAnswer((_) async => 0);
      when(() => obter(isbn)).thenAnswer((_) async => [ex1Fora]);
    },
    build: criar,
    seed: () => pronto,
    act: (bloc) => bloc.add(const ExemplarRetirado(codigo: 'EX-000001', motivo: 'Molhado')),
    expect: () => const [
      aGuardar,
      ExemplaresState(
        estado: ExemplaresEstado.pronto,
        isbn: isbn,
        exemplares: [ex1Fora],
        aviso: 'Exemplar retirado de circulação.',
      ),
    ],
    verify: (bloc) => expect(bloc.state.disponiveis, 0),
  );

  blocTest<ExemplaresBloc, ExemplaresState>(
    'CA-09.9: avisa que há uma reserva sem exemplares em circulação',
    setUp: () {
      when(() => retirar(any(), any())).thenAnswer((_) async => 1);
      when(() => obter(isbn)).thenAnswer((_) async => [ex1Fora]);
    },
    build: criar,
    seed: () => pronto,
    act: (bloc) => bloc.add(const ExemplarRetirado(codigo: 'EX-000001', motivo: 'Molhado')),
    expect: () => const [
      aGuardar,
      ExemplaresState(
        estado: ExemplaresEstado.pronto,
        isbn: isbn,
        exemplares: [ex1Fora],
        aviso: '1 reserva em espera sem exemplares em circulação',
      ),
    ],
  );

  blocTest<ExemplaresBloc, ExemplaresState>(
    'CA-09.4: exemplar emprestado — mostra a mensagem e a lista fica',
    setUp: () => when(() => retirar(any(), any()))
        .thenThrow(const Failure('Exemplar emprestado.')),
    build: criar,
    seed: () => pronto,
    act: (bloc) => bloc.add(const ExemplarRetirado(codigo: 'EX-000001', motivo: 'x')),
    expect: () => const [
      aGuardar,
      ExemplaresState(
        estado: ExemplaresEstado.falhou,
        isbn: isbn,
        exemplares: [ex1],
        mensagemErro: 'Exemplar emprestado.',
      ),
    ],
  );

  blocTest<ExemplaresBloc, ExemplaresState>(
    'CA-09.7: volta a pôr em circulação',
    setUp: () {
      when(() => repor('EX-000001', EstadoConservacao.bom)).thenAnswer((_) async {});
      when(() => obter(isbn)).thenAnswer((_) async => [ex1]);
    },
    build: criar,
    seed: () => const ExemplaresState(
      estado: ExemplaresEstado.pronto,
      isbn: isbn,
      exemplares: [ex1Fora],
    ),
    act: (bloc) => bloc.add(
      const ExemplarReposto(codigo: 'EX-000001', conservacao: EstadoConservacao.bom),
    ),
    expect: () => const [
      ExemplaresState(estado: ExemplaresEstado.aGuardar, isbn: isbn, exemplares: [ex1Fora]),
      ExemplaresState(
        estado: ExemplaresEstado.pronto,
        isbn: isbn,
        exemplares: [ex1],
        aviso: 'Exemplar de volta a circulação.',
      ),
    ],
  );

  blocTest<ExemplaresBloc, ExemplaresState>(
    'enquanto guarda, ignora outra alteração',
    build: criar,
    seed: () => aGuardar,
    act: (bloc) => bloc.add(const ExemplarAdicionado(EstadoConservacao.bom)),
    expect: () => const <ExemplaresState>[],
    verify: (_) => verifyNever(() => registar(any(), any())),
  );
}
