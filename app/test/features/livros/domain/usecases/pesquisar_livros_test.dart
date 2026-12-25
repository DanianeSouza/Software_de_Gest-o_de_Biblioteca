import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';
import 'package:biblioteca/features/livros/domain/entities/resultado_pesquisa.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/pesquisar_livros.dart';

class MockLivroRepository extends Mock implements LivroRepository {}

void main() {
  late MockLivroRepository repository;
  late PesquisarLivros pesquisar;

  const pagina = PaginaLivros(
    livros: [LivroResumo(isbn: '9789722525756', titulo: 'Os Lusíadas')],
    temMais: false,
  );

  setUp(() {
    repository = MockLivroRepository();
    pesquisar = PesquisarLivros(repository);
    when(() => repository.pesquisar(
          texto: any(named: 'texto'),
          generoId: any(named: 'generoId'),
          pagina: any(named: 'pagina'),
        )).thenAnswer((_) async => pagina);
  });

  test('CA-11.7: um ISBN-10 com hífenes abre o detalhe em ISBN-13', () async {
    expect(await pesquisar(texto: '0-306-40615-2'), const IsbnPesquisado('9780306406157'));
    verifyNever(() => repository.pesquisar(
          texto: any(named: 'texto'),
          generoId: any(named: 'generoId'),
          pagina: any(named: 'pagina'),
        ));
  });

  test('números que não são um ISBN válido pesquisam como texto', () async {
    expect(await pesquisar(texto: '9780306406158'), pagina);
    verify(() => repository.pesquisar(texto: '9780306406158', generoId: null, pagina: 0))
        .called(1);
  });

  test('CA-11.4: texto sem espaços a mais, género e página', () async {
    await pesquisar(texto: '  Christie ', generoId: 12, pagina: 2);

    verify(() => repository.pesquisar(texto: 'Christie', generoId: 12, pagina: 2)).called(1);
  });

  test('CA-11.3: sem texto, só o género', () async {
    await pesquisar(texto: '   ', generoId: 12);

    verify(() => repository.pesquisar(texto: null, generoId: 12, pagina: 0)).called(1);
  });
}
