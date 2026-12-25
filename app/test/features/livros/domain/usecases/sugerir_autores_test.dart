import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_ja_existe.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/sugerir_autores.dart';

class MockLivroRepository extends Mock implements LivroRepository {}

void main() {
  group('SugerirAutores (RN-07.5)', () {
    late MockLivroRepository repository;

    setUp(() => repository = MockLivroRepository());

    test('pede ao servidor os autores parecidos', () async {
      when(() => repository.sugerirAutores(any()))
          .thenAnswer((_) async => const [Autor(id: 3, nome: 'J.R.R. Tolkien')]);

      expect(
        await SugerirAutores(repository)(' Tolkien, J. R. R. '),
        const [Autor(id: 3, nome: 'J.R.R. Tolkien')],
      );
      verify(() => repository.sugerirAutores('Tolkien, J. R. R.')).called(1);
    });

    test('menos de 3 letras: não pergunta', () async {
      expect(await SugerirAutores(repository)('ab'), isEmpty);
      verifyNever(() => repository.sugerirAutores(any()));
    });
  });

  test('CA-06.4: LivroJaExiste diz qual é o livro', () {
    final erro = LivroJaExiste(isbn: '9780306406157', titulo: 'Livro de Teste');

    expect(erro.mensagem, 'Já existe um livro com este ISBN: "Livro de Teste".');
    expect(erro.isbn, '9780306406157');
  });

  group('DadosIsbn.aviso', () {
    DadosIsbn dados({bool encontrado = true, List<String> indisponiveis = const []}) =>
        DadosIsbn(
          isbn: '9780306406157',
          encontrado: encontrado,
          indisponiveis: indisponiveis,
          obtidoEm: DateTime(2026),
        );

    test('sem problemas: sem aviso', () => expect(dados().aviso, isNull));
    test('CA-07.5: nenhuma fonte conhece o ISBN',
        () => expect(dados(encontrado: false).aviso, DadosIsbn.naoEncontrado));
    test('CA-07.4: uma ou duas fontes indisponíveis', () {
      expect(dados(indisponiveis: ['Google Books']).aviso, 'Google Books indisponível');
      expect(
        dados(indisponiveis: ['Google Books', 'Open Library']).aviso,
        'Google Books e Open Library indisponíveis',
      );
    });
  });
}
