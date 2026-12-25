import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/core/error/failure.dart';

import '../../../../core/cache/cache_local_memoria.dart';
import 'package:biblioteca/features/livros/data/datasources/livro_remote_data_source.dart';
import 'package:biblioteca/features/livros/data/repositories/livro_repository_impl.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_ja_existe.dart';
import 'package:biblioteca/features/livros/domain/usecases/atualizar_livro.dart';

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

  group('extras do WP#2', () {
    test('CA-06.4: ISBN repetido diz qual é o livro', () async {
      when(() => remote.registar(any()))
          .thenThrow(PostgrestException(message: 'duplicate key', code: '23505'));
      when(() => remote.obterDetalhe(livro.isbn))
          .thenAnswer((_) async => const DetalheLivro(livro: livro, disponiveis: 1));

      await expectLater(
        repository.registar(livro),
        throwsA(LivroJaExiste(isbn: livro.isbn, titulo: livro.titulo)),
      );
    });

    test('RN-07.5: sem rede, sem sugestões (e sem erro)', () async {
      when(() => remote.sugerirAutores(any())).thenThrow(Exception('SocketException'));

      expect(await repository.sugerirAutores('Tolkien'), isEmpty);
    });
  });

  group('atualizar (card 33)', () {
    final versaoNova = DateTime.utc(2026, 12, 25, 21);

    test('devolve o livro com a versão nova', () async {
      when(() => remote.atualizar(any(), any())).thenAnswer((_) async => versaoNova);

      final guardado = await repository.atualizar(isbnAtual: livro.isbn, livro: livro);

      expect(guardado.atualizadoEm, versaoNova);
      expect(guardado.titulo, livro.titulo);
    });

    test('CA-08.8 (40001): conflito com outro bibliotecário', () async {
      when(() => remote.atualizar(any(), any()))
          .thenThrow(PostgrestException(message: 'alterado', code: '40001'));

      await expectLater(
        repository.atualizar(isbnAtual: livro.isbn, livro: livro),
        throwsA(AtualizarLivro.conflito),
      );
    });

    test('CA-08.5 (42501): só o bibliotecário altera', () async {
      when(() => remote.atualizar(any(), any()))
          .thenThrow(PostgrestException(message: 'rls', code: '42501'));

      await expectLater(
        repository.atualizar(isbnAtual: livro.isbn, livro: livro),
        throwsA(LivroRepositoryImpl.semPermissaoAlterar),
      );
    });
  });

  group('cópia local (card 60)', () {
    late CacheLocalMemoria cache;
    late LivroRepositoryImpl comCache;
    final hora = DateTime(2026, 12, 25, 20, 5);
    const resumo = LivroResumo(isbn: '9789720046710', titulo: 'Ensaio', autores: ['José Saramago']);

    setUp(() {
      cache = CacheLocalMemoria(agora: () => hora);
      comCache = LivroRepositoryImpl(remote, cache: cache);
    });

    When<Future<List<LivroResumo>>> pesquisaResponde() => when(() => remote.pesquisar(
          texto: any(named: 'texto'),
          generoId: any(named: 'generoId'),
          limite: any(named: 'limite'),
          desvio: any(named: 'desvio'),
        ));

    test('sem rede: devolve a última pesquisa guardada, com a hora', () async {
      pesquisaResponde().thenAnswer((_) async => const [resumo]);
      await comCache.pesquisar(texto: 'ensaio');

      pesquisaResponde().thenThrow(Exception('SocketException'));
      final pagina = await comCache.pesquisar(texto: 'ensaio');

      expect(pagina.livros, const [resumo]);
      expect(pagina.copiaDe, hora);
    });

    test('sem rede e sem cópia: mensagem de rede', () async {
      pesquisaResponde().thenThrow(Exception('SocketException'));

      await expectLater(comCache.pesquisar(texto: 'outro'), throwsA(Failure.semRede));
    });

    test('erro do servidor não usa a cópia', () async {
      pesquisaResponde().thenAnswer((_) async => const [resumo]);
      await comCache.pesquisar(texto: 'ensaio');

      pesquisaResponde().thenThrow(PostgrestException(message: 'x'));

      await expectLater(
        comCache.pesquisar(texto: 'ensaio'),
        throwsA(LivroRepositoryImpl.pesquisaFalhou),
      );
    });

    test('sem rede: devolve o detalhe guardado, com a hora', () async {
      const detalhe = DetalheLivro(livro: livro, disponiveis: 2);
      when(() => remote.obterDetalhe(any())).thenAnswer((_) async => detalhe);
      await comCache.obterDetalhe(livro.isbn);

      when(() => remote.obterDetalhe(any())).thenThrow(Exception('SocketException'));
      final copia = await comCache.obterDetalhe(livro.isbn);

      expect(copia?.livro.titulo, livro.titulo);
      expect(copia?.livro.autores.map((a) => a.nome), ['José Saramago']);
      expect(copia?.livro.generos, livro.generos);
      expect(copia?.disponiveis, 2);
      expect(copia?.copiaDe, hora);
    });
  });

  group('obterDetalhe', () {
    test('devolve o detalhe, ou null se o livro não existe', () async {
      when(() => remote.obterDetalhe('9789720046710'))
          .thenAnswer((_) async => const DetalheLivro(livro: livro, disponiveis: 2));
      when(() => remote.obterDetalhe('9780306406157')).thenAnswer((_) async => null);

      expect((await repository.obterDetalhe('9789720046710'))?.disponiveis, 2);
      expect(await repository.obterDetalhe('9780306406157'), isNull);
    });

    test('erro do servidor: mensagem do detalhe', () async {
      when(() => remote.obterDetalhe(any())).thenThrow(PostgrestException(message: 'x'));

      await expectLater(
        repository.obterDetalhe('9789720046710'),
        throwsA(LivroRepositoryImpl.detalheFalhou),
      );
    });
  });

  group('pesquisar', () {
    List<LivroResumo> livros(int n) =>
        [for (var i = 0; i < n; i++) LivroResumo(isbn: 'isbn$i', titulo: 'Livro $i')];

    void responde(int n) => when(() => remote.pesquisar(
          texto: any(named: 'texto'),
          generoId: any(named: 'generoId'),
          limite: any(named: 'limite'),
          desvio: any(named: 'desvio'),
        )).thenAnswer((_) async => livros(n));

    test('CA-11.5: 21 linhas = 20 livros e há mais', () async {
      responde(21);

      final pagina = await repository.pesquisar(texto: 'os', pagina: 1);

      expect(pagina.livros.length, 20);
      expect(pagina.temMais, isTrue);
      verify(() => remote.pesquisar(texto: 'os', generoId: null, limite: 21, desvio: 20))
          .called(1);
    });

    test('última página: não há mais', () async {
      responde(3);

      final pagina = await repository.pesquisar(generoId: 12);

      expect(pagina.livros.length, 3);
      expect(pagina.temMais, isFalse);
    });

    test('erro do servidor: mensagem de pesquisa', () async {
      when(() => remote.pesquisar(
            texto: any(named: 'texto'),
            generoId: any(named: 'generoId'),
            limite: any(named: 'limite'),
            desvio: any(named: 'desvio'),
          )).thenThrow(PostgrestException(message: 'x'));

      await expectLater(repository.pesquisar(), throwsA(LivroRepositoryImpl.pesquisaFalhou));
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
