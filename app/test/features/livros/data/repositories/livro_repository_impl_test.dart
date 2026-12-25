import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/data/datasources/livro_remote_data_source.dart';
import 'package:biblioteca/features/livros/data/repositories/livro_repository_impl.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';

class MockLivroRemoteDataSource extends Mock implements LivroRemoteDataSource {}

void main() {
  late MockLivroRemoteDataSource remote;
  late LivroRepositoryImpl repository;

  const livro = Livro(
    isbn: '9789720046710',
    titulo: 'Ensaio sobre a Cegueira',
    autores: [Autor(nome: 'José Saramago')],
    generos: [Genero(id: 1, nome: 'Romance')],
  );

  setUpAll(() => registerFallbackValue(livro));
  setUp(() {
    remote = MockLivroRemoteDataSource();
    repository = LivroRepositoryImpl(remote);
  });

  group('obterGeneros', () {
    test('devolve os géneros do servidor', () async {
      when(() => remote.obterGeneros())
          .thenAnswer((_) async => const [Genero(id: 1, nome: 'Romance')]);

      expect(await repository.obterGeneros(), const [Genero(id: 1, nome: 'Romance')]);
    });

    test('sem rede: mensagem de rede', () async {
      when(() => remote.obterGeneros()).thenThrow(Exception('timeout'));

      await expectLater(repository.obterGeneros(), throwsA(Failure.semRede));
    });
  });

  group('registar', () {
    test('com sucesso devolve o livro', () async {
      when(() => remote.registar(any())).thenAnswer((_) async => livro.isbn);

      expect(await repository.registar(livro), livro);
      verify(() => remote.registar(livro)).called(1);
    });

    test('ISBN repetido (23505): "Já existe um livro com este ISBN."', () async {
      when(() => remote.registar(any()))
          .thenThrow(PostgrestException(message: 'duplicate key', code: '23505'));

      await expectLater(repository.registar(livro), throwsA(LivroRepositoryImpl.isbnRepetido));
    });

    test('sem permissão (42501): só o bibliotecário regista', () async {
      when(() => remote.registar(any()))
          .thenThrow(PostgrestException(message: 'row-level security', code: '42501'));

      await expectLater(repository.registar(livro), throwsA(LivroRepositoryImpl.semPermissao));
    });

    test('dados inválidos (22023): passa a mensagem do servidor', () async {
      when(() => remote.registar(any()))
          .thenThrow(PostgrestException(message: 'ISBN inválido.', code: '22023'));

      await expectLater(repository.registar(livro), throwsA(const Failure('ISBN inválido.')));
    });

    test('outro erro do servidor: mensagem genérica', () async {
      when(() => remote.registar(any()))
          .thenThrow(PostgrestException(message: 'x', code: '99999'));

      await expectLater(repository.registar(livro), throwsA(LivroRepositoryImpl.naoRegistado));
    });

    test('sem rede: mensagem de rede', () async {
      when(() => remote.registar(any())).thenThrow(Exception('SocketException'));

      await expectLater(repository.registar(livro), throwsA(Failure.semRede));
    });
  });

  group('obterDadosIsbn', () {
    final dados = DadosIsbn(isbn: '9789720046710', encontrado: true, obtidoEm: DateTime(2026));

    test('devolve os dados das fontes', () async {
      when(() => remote.obterDadosIsbn(any())).thenAnswer((_) async => dados);

      expect(await repository.obterDadosIsbn('9789720046710'), dados);
    });

    test('a Edge Function falhou: pode preencher à mão', () async {
      when(() => remote.obterDadosIsbn(any())).thenThrow(FunctionException(status: 500));

      await expectLater(
        repository.obterDadosIsbn('9789720046710'),
        throwsA(LivroRepositoryImpl.fontesIndisponiveis),
      );
    });

    test('sessão terminou (401)', () async {
      when(() => remote.obterDadosIsbn(any())).thenThrow(FunctionException(status: 401));

      await expectLater(
        repository.obterDadosIsbn('9789720046710'),
        throwsA(LivroRepositoryImpl.sessaoTerminou),
      );
    });

    test('não é bibliotecário (403)', () async {
      when(() => remote.obterDadosIsbn(any())).thenThrow(FunctionException(status: 403));

      await expectLater(
        repository.obterDadosIsbn('9789720046710'),
        throwsA(LivroRepositoryImpl.soBibliotecarioConsulta),
      );
    });

    test('sem rede: mensagem de rede', () async {
      when(() => remote.obterDadosIsbn(any())).thenThrow(Exception('SocketException'));

      await expectLater(repository.obterDadosIsbn('9789720046710'), throwsA(Failure.semRede));
    });
  });
}
