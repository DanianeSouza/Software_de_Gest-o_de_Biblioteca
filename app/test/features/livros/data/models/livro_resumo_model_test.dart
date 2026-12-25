import 'package:flutter_test/flutter_test.dart';

import 'package:biblioteca/features/livros/data/models/livro_resumo_model.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';

void main() {
  test('lê uma linha da pesquisar_livros', () {
    expect(
      LivroResumoModel.fromJson(const {
        'isbn': '9789722525756',
        'titulo': 'Os Lusíadas',
        'capa_path': null,
        'autores': ['Luís de Camões'],
        'exemplares_disponiveis': 2,
      }),
      const LivroResumo(
        isbn: '9789722525756',
        titulo: 'Os Lusíadas',
        autores: ['Luís de Camões'],
        exemplaresDisponiveis: 2,
      ),
    );
  });

  test('livro sem autores nem exemplares', () {
    final livro = LivroResumoModel.fromJson(const {'isbn': '9789722525756', 'titulo': 'T'});
    expect(livro.autores, isEmpty);
    expect(livro.exemplaresDisponiveis, 0);
  });
}
