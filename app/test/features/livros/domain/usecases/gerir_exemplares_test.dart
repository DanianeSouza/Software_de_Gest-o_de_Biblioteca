import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';
import 'package:biblioteca/features/livros/domain/repositories/exemplar_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/gerir_exemplares.dart';

class MockExemplarRepository extends Mock implements ExemplarRepository {}

void main() {
  late MockExemplarRepository repository;

  setUpAll(() => registerFallbackValue(EstadoConservacao.bom));
  setUp(() => repository = MockExemplarRepository());

  test('RegistarExemplar devolve o código gerado pelo servidor', () async {
    when(() => repository.registar(any(), any())).thenAnswer((_) async => 'EX-000123');

    expect(await RegistarExemplar(repository)('9789722525756', EstadoConservacao.bom), 'EX-000123');
  });

  test('RetirarExemplar envia o motivo sem espaços a mais', () async {
    when(() => repository.retirar(any(), any())).thenAnswer((_) async => 0);

    await RetirarExemplar(repository)('EX-000123', '  Capa rasgada ');

    verify(() => repository.retirar('EX-000123', 'Capa rasgada')).called(1);
  });

  test('RetirarExemplar sem motivo não chama o servidor', () async {
    await expectLater(
      RetirarExemplar(repository)('EX-000123', '   '),
      throwsA(RetirarExemplar.semMotivo),
    );
    verifyNever(() => repository.retirar(any(), any()));
  });

  test('os estados convertem-se de e para os valores da base de dados', () {
    expect(EstadoConservacao.deValor('razoavel'), EstadoConservacao.razoavel);
    expect(EstadoCirculacao.deValor('fora_circulacao'), EstadoCirculacao.foraCirculacao);
    expect(EstadoCirculacao.foraCirculacao.valor, 'fora_circulacao');
  });
}
