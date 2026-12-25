import 'package:biblioteca/core/error/failure.dart';

/// Caso de uso: valida um ISBN e devolve-o sempre em ISBN-13 (CL-20).
///
/// Aceita ISBN-10 e ISBN-13, com ou sem hífenes e espaços. Verifica o dígito
/// de controlo e converte um ISBN-10 para ISBN-13 (prefixo 978).
class ValidarIsbn {
  const ValidarIsbn();

  static const mensagemInvalido =
      'ISBN inválido. Confirme os 10 ou 13 algarismos (sem letras, exceto um X final no ISBN-10).';

  String call(String isbn) {
    final limpo = isbn.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

    if (RegExp(r'^\d{9}[\dX]$').hasMatch(limpo) && _isbn10Valido(limpo)) {
      final base = '978${limpo.substring(0, 9)}';
      return '$base${_digitoIsbn13(base)}';
    }
    if (RegExp(r'^97[89]\d{10}$').hasMatch(limpo) &&
        _digitoIsbn13(limpo.substring(0, 12)) == limpo[12]) {
      return limpo;
    }
    throw const Failure(mensagemInvalido);
  }

  /// ISBN-10: soma dos dígitos × pesos 10…1 tem de ser múltiplo de 11 (X = 10).
  bool _isbn10Valido(String isbn) {
    var soma = 0;
    for (var i = 0; i < 10; i++) {
      final c = isbn[i];
      final valor = c == 'X' ? 10 : int.parse(c);
      if (c == 'X' && i != 9) return false;
      soma += (10 - i) * valor;
    }
    return soma % 11 == 0;
  }

  /// ISBN-13: dígito de controlo a partir dos 12 primeiros (pesos 1 e 3).
  String _digitoIsbn13(String doze) {
    var soma = 0;
    for (var i = 0; i < 12; i++) {
      soma += int.parse(doze[i]) * (i.isEven ? 1 : 3);
    }
    return ((10 - soma % 10) % 10).toString();
  }
}
