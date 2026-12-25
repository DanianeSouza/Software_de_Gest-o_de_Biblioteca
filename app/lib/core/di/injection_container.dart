import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/core/cache/cache_local.dart';
import 'package:biblioteca/core/cache/cache_local_sqflite.dart';

import 'package:biblioteca/features/livros/livros_injection.dart';

final sl = GetIt.instance;

/// Único ponto de injeção de dependências (RNF-D03), como no LAB03.
///
/// Cada feature tem o seu ficheiro `<feature>_injection.dart` com uma função
/// `init<Feature>()` que regista o datasource, o repositório, os use cases e o Bloc.
/// Aqui só se acrescenta UMA linha por feature (menos conflitos no Git).
Future<void> setupDependencies() async {
  // Externos
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  sl.registerLazySingleton<CacheLocal>(() => CacheLocalSqflite()); // card 60

  // Features (descomentar à medida que cada uma é criada)
  // initAuth();         // card 23 (Diogo)
  // initLeitores();     // WP#1
  initLivros();         // WP#2
  // initEmprestimos();  // WP#3
  // initAvaliacoes();   // WP#4
}
