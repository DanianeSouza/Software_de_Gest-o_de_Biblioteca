import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/data/datasources/exemplar_remote_data_source.dart';
import 'package:biblioteca/features/livros/data/models/exemplar_model.dart';
import 'package:biblioteca/features/livros/data/repositories/exemplar_repository_impl.dart';
import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';

class MockExemplarRemoteDataSource extends Mock implements ExemplarRemoteDataSource {}

void main() {
  test('ExemplarModel lê uma linha da tabela exemplares', () {
    expect(
      ExemplarModel.fromJson(const {
        'codigo': 'EX-000123',
        'isbn': '9789722525756',
        'estado_conservacao': 'mau',
        'estado_circulacao': 'fora_circulacao',
        'motivo_retirada': 'Capa rasgada',
      }),
      const Exemplar(
        codigo: 'EX-000123',
        isbn: '9789722525756',
        conservacao: EstadoConservacao.mau,
        circulacao: EstadoCirculacao.foraCirculacao,
        motivoRetirada: 'Capa rasgada',
      ),
    );
  });

  group('ExemplarRepositoryImpl', () {
    late MockExemplarRemoteDataSource remote;
    late ExemplarRepositoryImpl repository;

    setUpAll(() => registerFallbackValue(EstadoConservacao.bom));
    setUp(() {
      remote = MockExemplarRemoteDataSource();
      repository = ExemplarRepositoryImpl(remote);
    });

    test('devolve o nº de reservas que ficam sem exemplares', () async {
      when(() => remote.retirar(any(), any())).thenAnswer((_) async => 1);

      expect(await repository.retirar('EX-000123', 'Molhado'), 1);
    });

    test('CA-09.4: "Exemplar emprestado." vem do servidor tal como está', () async {
      when(() => remote.retirar(any(), any()))
          .thenThrow(PostgrestException(message: 'Exemplar emprestado.', code: '22023'));

      await expectLater(
        repository.retirar('EX-000123', 'x'),
        throwsA(const Failure('Exemplar emprestado.')),
      );
    });

    test('ISBN que não existe (23503)', () async {
      when(() => remote.registar(any(), any()))
          .thenThrow(PostgrestException(message: 'fk', code: '23503'));

      await expectLater(
        repository.registar('9780000000002', EstadoConservacao.bom),
        throwsA(ExemplarRepositoryImpl.livroNaoExiste),
      );
    });

    test('leitor (42501): só o bibliotecário', () async {
      when(() => remote.repor(any(), any()))
          .thenThrow(PostgrestException(message: 'rls', code: '42501'));

      await expectLater(
        repository.repor('EX-000123', EstadoConservacao.bom),
        throwsA(ExemplarRepositoryImpl.semPermissao),
      );
    });

    test('sem rede ao carregar', () async {
      when(() => remote.obterExemplares(any())).thenThrow(Exception('SocketException'));

      await expectLater(repository.obterExemplares('9789722525756'), throwsA(Failure.semRede));
    });
  });
}
