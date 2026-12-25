import 'package:flutter_test/flutter_test.dart';

import 'package:biblioteca/core/error/failure.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';

void main() {
  const validarIsbn = ValidarIsbn();

  group('ValidarIsbn', () {
    test('aceita um ISBN-13 válido e devolve-o igual', () {
      expect(validarIsbn('9789720046710'), '9789720046710');
    });

    test('aceita um ISBN-13 com hífenes e espaços', () {
      expect(validarIsbn(' 978-972-0-04671-0 '), '9789720046710');
    });

    test('converte um ISBN-10 válido para ISBN-13', () {
      expect(validarIsbn('0306406152'), '9780306406157');
    });

    test('converte um ISBN-10 terminado em X', () {
      expect(validarIsbn('0-8044-2957-x'), '9780804429573');
    });

    test('recusa um ISBN-13 com o dígito de controlo errado', () {
      expect(() => validarIsbn('9780306406158'), throwsA(const Failure(ValidarIsbn.mensagemInvalido)));
    });

    test('recusa um ISBN-10 com o dígito de controlo errado', () {
      expect(() => validarIsbn('0306406153'), throwsA(isA<Failure>()));
    });

    test('recusa um ISBN-13 que não começa por 978 ou 979', () {
      expect(() => validarIsbn('1234567890128'), throwsA(isA<Failure>()));
    });

    test('recusa texto com letras ou com o tamanho errado', () {
      expect(() => validarIsbn('97897200467AB'), throwsA(isA<Failure>()));
      expect(() => validarIsbn('12345'), throwsA(isA<Failure>()));
      expect(() => validarIsbn(''), throwsA(isA<Failure>()));
    });
  });
}
