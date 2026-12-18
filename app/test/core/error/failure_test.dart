import 'package:flutter_test/flutter_test.dart';

import 'package:biblioteca/core/error/failure.dart';

void main() {
  group('Failure', () {
    test('dois Failure com a mesma mensagem são iguais', () {
      expect(const Failure('Erro'), const Failure('Erro'));
    });

    test('toString devolve a mensagem para o utilizador', () {
      expect(Failure.semRede.toString(), contains('Sem ligação'));
    });

    test('pode ser lançado e apanhado como exceção', () {
      expect(() => throw Failure.inesperado, throwsA(isA<Failure>()));
    });
  });
}
