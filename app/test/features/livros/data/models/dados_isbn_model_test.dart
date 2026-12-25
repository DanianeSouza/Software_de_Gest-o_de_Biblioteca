import 'package:flutter_test/flutter_test.dart';

import 'package:biblioteca/features/livros/data/models/dados_isbn_model.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';

void main() {
  test('lê a resposta da obter-dados-isbn, campo a campo', () {
    final dados = DadosIsbnModel.fromJson(const {
      'isbn': '9789720046710',
      'encontrado': true,
      'campos': {
        'titulo': [
          {'valor': 'Ensaio sobre a Cegueira', 'fontes': ['Google Books', 'Open Library']},
        ],
        'autores': [
          {'valor': ['José Saramago'], 'fontes': ['Google Books']},
        ],
        'descricao': [
          {'valor': 'Curta.', 'fontes': ['Google Books']},
          {'valor': 'Longa.', 'fontes': ['Open Library']},
        ],
        'capa': [],
      },
      'indisponiveis': [],
      'obtidoEm': '2026-12-25T14:00:00.000Z',
    });

    expect(dados.encontrado, isTrue);
    expect(dados.titulos, const [
      OpcaoCampo(valor: 'Ensaio sobre a Cegueira', fontes: ['Google Books', 'Open Library']),
    ]);
    expect(dados.autores, const [
      OpcaoCampo(valor: ['José Saramago'], fontes: ['Google Books']),
    ]);
    expect(dados.descricoes.map((o) => o.fontes.single), ['Google Books', 'Open Library']);
    expect(dados.capas, isEmpty);
    expect(dados.obtidoEm, DateTime.utc(2026, 12, 25, 14));
  });

  test('ISBN desconhecido e uma fonte indisponível', () {
    final dados = DadosIsbnModel.fromJson(const {
      'isbn': '9789720046710',
      'encontrado': false,
      'campos': {'titulo': [], 'autores': [], 'descricao': [], 'capa': []},
      'indisponiveis': ['Google Books'],
      'obtidoEm': '2026-12-25T14:00:00.000Z',
    });

    expect(dados.encontrado, isFalse);
    expect(dados.titulos, isEmpty);
    expect(dados.indisponiveis, ['Google Books']);
  });
}
