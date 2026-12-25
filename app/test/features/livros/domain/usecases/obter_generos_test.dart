import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';

class MockLivroRepository extends Mock implements LivroRepository {}

void main() {
  test('devolve os géneros do repositório', () async {
    final repository = MockLivroRepository();
    when(() => repository.obterGeneros())
        .thenAnswer((_) async => const [Genero(id: 1, nome: 'Romance')]);

    expect(await ObterGeneros(repository)(), const [Genero(id: 1, nome: 'Romance')]);
  });
}
