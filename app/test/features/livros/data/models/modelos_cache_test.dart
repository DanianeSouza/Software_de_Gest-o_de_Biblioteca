import 'package:flutter_test/flutter_test.dart';

import 'package:biblioteca/features/livros/data/models/detalhe_livro_model.dart';
import 'package:biblioteca/features/livros/data/models/livro_resumo_model.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';

/// O toJson de cada model tem de voltar a dar o mesmo objeto com o fromJson (card 60).
void main() {
  test('LivroResumo: toJson e fromJson dão o mesmo livro', () {
    const livro = LivroResumo(
      isbn: '9789722525756',
      titulo: 'Os Lusíadas',
      autores: ['Luís de Camões'],
      exemplaresDisponiveis: 2,
    );

    expect(LivroResumoModel.fromJson(LivroResumoModel.toJson(livro)), livro);
  });

  test('DetalheLivro: toJson e fromJson dão o mesmo detalhe', () {
    const detalhe = DetalheLivro(
      livro: Livro(
        isbn: '9789720046710',
        titulo: 'Ensaio sobre a Cegueira',
        descricao: 'Romance.',
        autores: [Autor(id: 5, nome: 'José Saramago'), Autor(id: 8, nome: 'Outro')],
        generos: [Genero(id: 1, nome: 'Romance')],
      ),
      disponiveis: 3,
    );

    expect(DetalheLivroModel.fromJson(DetalheLivroModel.toJson(detalhe)), detalhe);
  });
}
