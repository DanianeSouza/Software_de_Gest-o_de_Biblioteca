import 'package:biblioteca/core/cache/cache_local.dart';

/// CacheLocal em memória, só para os testes (não precisa de SQLite).
class CacheLocalMemoria implements CacheLocal {
  CacheLocalMemoria({DateTime Function()? agora}) : _agora = agora ?? DateTime.now;

  final DateTime Function() _agora;
  final Map<String, EntradaCache> guardadas = {};

  @override
  Future<void> guardar(String chave, Object? json) async {
    guardadas[chave] = EntradaCache(json: json, guardadoEm: _agora());
  }

  @override
  Future<EntradaCache?> ler(String chave) async => guardadas[chave];
}
