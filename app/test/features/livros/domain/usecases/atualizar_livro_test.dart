import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/atualizar_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

class MockLivroRepository extends Mock implements LivroRepository {}

void main() {
  late MockLivroRepository repository;
  late AtualizarLivro atualizar;

  final versao = DateTime.utc(2026, 12, 25, 20);
  final livro = Livro(
    isbn: '978-0-306-40615-7', // CA-08.6: o ISBN corrigido, com hífenes
    titulo: '  Título novo ',
    autores: const [Autor(nome: 'Ana')],
    generos: const [Genero(id: 1, nome: 'Romance')],
    atualizadoEm: versao,
  );

  setUpAll(() => registerFallbackValue(livro));
  setUp(() {
    repository = MockLivroRepository();
    atualizar = AtualizarLivro(repository);
    when(() => repository.atualizar(isbnAtual: any(named: 'isbnAtual'), livro: any(named: 'livro')))
        .thenAnswer((i) async => i.namedArguments[#livro] as Livro);
  });

  test('CA-08.1 / CA-08.6: envia o ISBN-13 e o título sem espaços a mais, com a versão', () async {
    final guardado = await atualizar(isbnAtual: '9780140328721', livro: livro);

    expect(guardado.isbn, '9780306406157');
    expect(guardado.titulo, 'Título novo');
    expect(guardado.atualizadoEm, versao);
    verify(() => repository.atualizar(isbnAtual: '9780140328721', livro: guardado)).called(1);
  });

  test('CA-08.4: ISBN novo inválido não chama o servidor', () async {
    final invalido = Livro(
      isbn: '9780306406158',
      titulo: 'T',
      autores: const [Autor(nome: 'Ana')],
      generos: const [Genero(id: 1, nome: 'Romance')],
      atualizadoEm: versao,
    );

    await expectLater(
      atualizar(isbnAtual: '9780140328721', livro: invalido),
      throwsA(const Failure(ValidarIsbn.mensagemInvalido)),
    );
    verifyNever(() => repository.atualizar(isbnAtual: any(named: 'isbnAtual'), livro: any(named: 'livro')));
  });

  test('sem a versão do formulário não guarda', () async {
    const semVersao = Livro(
      isbn: '9780306406157',
      titulo: 'T',
      autores: [Autor(nome: 'Ana')],
      generos: [Genero(id: 1, nome: 'Romance')],
    );

    await expectLater(
      atualizar(isbnAtual: '9780306406157', livro: semVersao),
      throwsA(AtualizarLivro.semVersao),
    );
  });
}
