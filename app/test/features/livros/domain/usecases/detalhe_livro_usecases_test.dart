import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/detalhe_livro_usecases.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

class MockLivroRepository extends Mock implements LivroRepository {}

void main() {
  late MockLivroRepository repository;
  late ObterDetalheLivro obterDetalhe;

  const detalhe = DetalheLivro(
    livro: Livro(isbn: '9780306406157', titulo: 'T', autores: [], generos: []),
    disponiveis: 2,
  );

  setUp(() {
    repository = MockLivroRepository();
    obterDetalhe = ObterDetalheLivro(repository);
  });

  test('CA-10.4: um ISBN-10 com hífenes abre o livro em ISBN-13', () async {
    when(() => repository.obterDetalhe(any())).thenAnswer((_) async => detalhe);

    expect(await obterDetalhe('0-306-40615-2'), detalhe);
    verify(() => repository.obterDetalhe('9780306406157')).called(1);
  });

  test('CA-10.5: ISBN que não existe → "Livro não encontrado"', () async {
    when(() => repository.obterDetalhe(any())).thenAnswer((_) async => null);

    await expectLater(obterDetalhe('9780306406157'), throwsA(ObterDetalheLivro.naoEncontrado));
  });

  test('ISBN inválido: não chama o servidor', () async {
    await expectLater(
      obterDetalhe('9780306406158'),
      throwsA(const Failure(ValidarIsbn.mensagemInvalido)),
    );
    verifyNever(() => repository.obterDetalhe(any()));
  });

  group('DetalheLivro.acao', () {
    test('CA-10.6: sem sessão → entrar para requisitar', () {
      expect(detalhe.acao(comSessao: false), AcaoLivro.entrarParaRequisitar);
    });

    test('CA-10.1: com exemplares disponíveis → requisitar', () {
      expect(detalhe.acao(comSessao: true), AcaoLivro.requisitar);
      expect(detalhe.textoDisponiveis, '2 disponíveis');
    });

    test('CA-10.2: nenhum disponível → reservar', () {
      final semExemplares = detalhe.copyWith(disponiveis: 0);
      expect(semExemplares.acao(comSessao: true), AcaoLivro.reservar);
      expect(semExemplares.textoDisponiveis, 'Nenhum disponível');
    });
  });
}
