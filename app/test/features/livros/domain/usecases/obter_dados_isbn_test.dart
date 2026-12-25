import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

class MockLivroRepository extends Mock implements LivroRepository {}

void main() {
  late MockLivroRepository repository;
  late ObterDadosIsbn obterDadosIsbn;

  setUp(() {
    repository = MockLivroRepository();
    obterDadosIsbn = ObterDadosIsbn(repository);
  });

  test('converte o ISBN-10 para ISBN-13 antes de consultar as fontes', () async {
    final dados = DadosIsbn(isbn: '9780306406157', encontrado: false, obtidoEm: DateTime(2026));
    when(() => repository.obterDadosIsbn(any())).thenAnswer((_) async => dados);

    expect(await obterDadosIsbn('0-306-40615-2'), dados);
    verify(() => repository.obterDadosIsbn('9780306406157')).called(1);
  });

  test('ISBN inválido: não chama o servidor', () async {
    await expectLater(
      obterDadosIsbn('9780306406158'),
      throwsA(const Failure(ValidarIsbn.mensagemInvalido)),
    );
    verifyNever(() => repository.obterDadosIsbn(any()));
  });
}
