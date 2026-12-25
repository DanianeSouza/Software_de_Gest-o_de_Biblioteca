import 'package:flutter_test/flutter_test.dart';

import 'package:biblioteca/features/livros/data/models/detalhe_livro_model.dart';

void main() {
  const base = {
    'isbn': '9780306406157',
    'titulo': 'Livro de Teste',
    'livro_autores': [],
    'livro_generos': [],
  };

  test('lê o livro e o nº de disponíveis', () {
    final detalhe = DetalheLivroModel.fromJson({
      ...base,
      'disponibilidade_livros': {'exemplares_disponiveis': 2},
    });

    expect(detalhe.livro.titulo, 'Livro de Teste');
    expect(detalhe.disponiveis, 2);
  });

  test('aceita a ligação como lista', () {
    final detalhe = DetalheLivroModel.fromJson({
      ...base,
      'disponibilidade_livros': [
        {'exemplares_disponiveis': 1},
      ],
    });

    expect(detalhe.disponiveis, 1);
  });

  test('sem linha de disponibilidade: 0', () {
    expect(DetalheLivroModel.fromJson({...base, 'disponibilidade_livros': null}).disponiveis, 0);
  });
}
