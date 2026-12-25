import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/campo_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/registar_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

class MockLivroRepository extends Mock implements LivroRepository {}

void main() {
  late MockLivroRepository repository;
  late RegistarLivro registarLivro;

  const romance = Genero(id: 1, nome: 'Romance');
  const livroValido = Livro(
    isbn: '0306406152', // ISBN-10: tem de ser guardado como 9780306406157
    titulo: '  Ensaio sobre a Cegueira ',
    autores: [Autor(nome: ' José Saramago ')],
    generos: [romance],
    descricao: '   ',
  );

  setUpAll(() => registerFallbackValue(livroValido));

  setUp(() {
    repository = MockLivroRepository();
    registarLivro = RegistarLivro(repository);
    when(() => repository.registar(any())).thenAnswer(
      (invocation) async => invocation.positionalArguments.first as Livro,
    );
  });

  group('RegistarLivro', () {
    test('envia ao repositório o ISBN-13 e os textos sem espaços a mais', () async {
      final guardado = await registarLivro(livroValido);

      expect(guardado.isbn, '9780306406157');
      expect(guardado.titulo, 'Ensaio sobre a Cegueira');
      expect(guardado.autores, const [Autor(nome: 'José Saramago')]);
      expect(guardado.descricao, isNull);
      verify(() => repository.registar(guardado)).called(1);
    });

    test('mantém a fonte de cada campo escolhido (RN-07.3)', () async {
      const comOrigens = Livro(
        isbn: '9780306406157',
        titulo: 'T',
        autores: [Autor(nome: 'A')],
        generos: [romance],
        origens: {CampoLivro.titulo: 'Open Library'},
      );

      final guardado = await registarLivro(comOrigens);

      expect(guardado.origens, const {CampoLivro.titulo: 'Open Library'});
    });

    test('recusa um ISBN inválido sem chamar o repositório', () async {
      const livro = Livro(isbn: '123', titulo: 'X', autores: [Autor(nome: 'A')], generos: [romance]);

      await expectLater(
        registarLivro(livro),
        throwsA(const Failure(ValidarIsbn.mensagemInvalido)),
      );
      verifyNever(() => repository.registar(any()));
    });

    test('recusa um livro sem título', () async {
      const livro = Livro(isbn: '9789720046710', titulo: '   ', autores: [Autor(nome: 'A')], generos: [romance]);

      await expectLater(registarLivro(livro), throwsA(const Failure('Escreva o título do livro.')));
      verifyNever(() => repository.registar(any()));
    });

    test('recusa um livro sem autores (ou só com nomes vazios)', () async {
      const livro = Livro(isbn: '9789720046710', titulo: 'T', autores: [Autor(nome: ' ')], generos: [romance]);

      await expectLater(registarLivro(livro), throwsA(const Failure('Indique pelo menos um autor.')));
      verifyNever(() => repository.registar(any()));
    });

    test('recusa um livro sem géneros', () async {
      const livro = Livro(isbn: '9789720046710', titulo: 'T', autores: [Autor(nome: 'A')], generos: []);

      await expectLater(registarLivro(livro), throwsA(const Failure('Escolha pelo menos um género.')));
      verifyNever(() => repository.registar(any()));
    });

    test('passa ao ecrã o Failure do repositório (ex.: ISBN repetido)', () async {
      when(() => repository.registar(any()))
          .thenThrow(const Failure('Já existe um livro com este ISBN.'));

      await expectLater(
        registarLivro(livroValido),
        throwsA(const Failure('Já existe um livro com este ISBN.')),
      );
    });
  });
}
