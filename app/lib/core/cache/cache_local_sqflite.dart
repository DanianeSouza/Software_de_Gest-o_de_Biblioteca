import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:biblioteca/core/cache/cache_local.dart';

/// [CacheLocal] numa base de dados SQLite no telemóvel (sqflite, como no M5).
///
/// Uma só tabela `cache(chave, json, guardado_em)`. Ficam só as 200 cópias mais
/// recentes, para não ocupar espaço sem limite.
class CacheLocalSqflite implements CacheLocal {
  CacheLocalSqflite({this.nomeFicheiro = 'biblioteca_cache.db', this.maximo = 200});

  final String nomeFicheiro;
  final int maximo;

  Future<Database>? _db;

  /// Abre a base de dados só quando é precisa pela primeira vez.
  Future<Database> get _base => _db ??= _abrir();

  Future<Database> _abrir() async => openDatabase(
        join(await getDatabasesPath(), nomeFicheiro),
        version: 1,
        onCreate: (db, _) => db.execute(
          'create table cache (chave text primary key, json text not null, guardado_em integer not null)',
        ),
      );

  @override
  Future<void> guardar(String chave, Object? json) async {
    final db = await _base;
    await db.insert(
      'cache',
      {
        'chave': chave,
        'json': jsonEncode(json),
        'guardado_em': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await db.execute(
      'delete from cache where chave not in '
      '(select chave from cache order by guardado_em desc limit ?)',
      [maximo],
    );
  }

  @override
  Future<EntradaCache?> ler(String chave) async {
    final db = await _base;
    final linhas = await db.query('cache', where: 'chave = ?', whereArgs: [chave], limit: 1);
    if (linhas.isEmpty) return null;
    final linha = linhas.first;
    return EntradaCache(
      json: jsonDecode(linha['json'] as String),
      guardadoEm: DateTime.fromMillisecondsSinceEpoch(linha['guardado_em'] as int),
    );
  }
}
