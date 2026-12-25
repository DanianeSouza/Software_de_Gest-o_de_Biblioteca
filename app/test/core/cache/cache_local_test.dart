import 'package:flutter_test/flutter_test.dart';

import 'package:biblioteca/core/cache/cache_local.dart';

import 'cache_local_memoria.dart';

void main() {
  test('aviso com a hora e o dia da cópia', () {
    expect(
      avisoCopiaLocal(DateTime(2026, 12, 25, 20, 5)),
      'Sem ligação. A mostrar os dados guardados às 20:05 de 25/12.',
    );
  });

  test('guardar substitui a cópia anterior da mesma chave', () async {
    final cache = CacheLocalMemoria(agora: () => DateTime(2026, 12, 25));

    await cache.guardar('a', {'n': 1});
    await cache.guardar('a', {'n': 2});

    expect((await cache.ler('a'))?.json, {'n': 2});
    expect(await cache.ler('b'), isNull);
  });
}
