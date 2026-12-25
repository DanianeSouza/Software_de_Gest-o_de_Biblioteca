import 'package:flutter_test/flutter_test.dart';

import 'package:biblioteca/features/livros/data/models/genero_model.dart';
import 'package:biblioteca/features/livros/data/models/livro_model.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/campo_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';

void main() {
  group('GeneroModel', () {
    test('lê o id e o nome', () {
      expect(GeneroModel.fromJson(const {'id': 3, 'nome': 'Policial'}),
          const Genero(id: 3, nome: 'Policial'));
    });
  });

  group('LivroModel.fromJson', () {
    test('lê o livro com os autores pela ordem e os géneros', () {
      final livro = LivroModel.fromJson(const {
        'isbn': '9789720046710',
        'titulo': 'Ensaio sobre a Cegueira',
        'descricao': null,
        'capa_path': '9789720046710.jpg',
        'livro_autores': [
          {'ordem': 2, 'autores': {'id': 8, 'nome': 'Segundo Autor'}},
          {'ordem': 1, 'autores': {'id': 5, 'nome': 'José Saramago'}},
        ],
        'livro_generos': [
          {'generos': {'id': 1, 'nome': 'Romance'}},
        ],
      });

      expect(livro.autores, const [Autor(id: 5, nome: 'José Saramago'), Autor(id: 8, nome: 'Segundo Autor')]);
      expect(livro.generos, const [Genero(id: 1, nome: 'Romance')]);
      expect(livro.capaPath, '9789720046710.jpg');
      expect(livro.descricao, isNull);
    });

    test('sem autores nem géneros devolve listas vazias', () {
      final livro = LivroModel.fromJson(const {'isbn': '9789720046710', 'titulo': 'T'});
      expect(livro.autores, isEmpty);
      expect(livro.generos, isEmpty);
    });
  });

  group('LivroModel.paramsRegisto', () {
    test('envia os nomes dos autores e os ids dos géneros', () {
      const livro = Livro(
        isbn: '9789720046710',
        titulo: 'Ensaio sobre a Cegueira',
        autores: [Autor(id: 5, nome: 'José Saramago'), Autor(nome: 'Novo Autor')],
        generos: [Genero(id: 1, nome: 'Romance'), Genero(id: 4, nome: 'Clássicos')],
      );

      expect(LivroModel.paramsRegisto(livro), {
        'p_isbn': '9789720046710',
        'p_titulo': 'Ensaio sobre a Cegueira',
        'p_descricao': null,
        'p_capa_path': null,
        'p_autores': ['José Saramago', 'Novo Autor'],
        'p_generos': [1, 4],
        'p_origens': <String, String>{},
      });
    });

    test('envia a fonte de cada campo escolhido (RN-07.3)', () {
      const livro = Livro(
        isbn: '9789720046710',
        titulo: 'T',
        autores: [Autor(nome: 'A')],
        generos: [Genero(id: 1, nome: 'Romance')],
        origens: {CampoLivro.titulo: 'Google Books', CampoLivro.capa: 'Open Library'},
      );

      expect(LivroModel.paramsRegisto(livro)['p_origens'], {
        'titulo': 'Google Books',
        'capa': 'Open Library',
      });
    });
  });
}
