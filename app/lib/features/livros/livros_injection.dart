import 'package:biblioteca/core/di/injection_container.dart';
import 'package:biblioteca/features/livros/data/datasources/exemplar_remote_data_source.dart';
import 'package:biblioteca/features/livros/data/datasources/livro_remote_data_source.dart';
import 'package:biblioteca/features/livros/data/repositories/exemplar_repository_impl.dart';
import 'package:biblioteca/features/livros/data/repositories/livro_repository_impl.dart';
import 'package:biblioteca/features/livros/domain/repositories/exemplar_repository.dart';
import 'package:biblioteca/features/livros/domain/repositories/livro_repository.dart';
import 'package:biblioteca/features/livros/domain/usecases/atualizar_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/detalhe_livro_usecases.dart';
import 'package:biblioteca/features/livros/domain/usecases/gerir_exemplares.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/usecases/obter_generos.dart';
import 'package:biblioteca/features/livros/domain/usecases/pesquisar_livros.dart';
import 'package:biblioteca/features/livros/domain/usecases/registar_livro.dart';
import 'package:biblioteca/features/livros/domain/usecases/sugerir_autores.dart';
import 'package:biblioteca/features/livros/domain/usecases/validar_isbn.dart';
import 'package:biblioteca/features/livros/presentation/bloc/detalhe_livro_bloc.dart';
import 'package:biblioteca/features/livros/presentation/bloc/editar_livro_bloc.dart';
import 'package:biblioteca/features/livros/presentation/bloc/exemplares_bloc.dart';
import 'package:biblioteca/features/livros/presentation/bloc/livro_form_bloc.dart';
import 'package:biblioteca/features/livros/presentation/bloc/pesquisa_bloc.dart';

/// Regista as dependências da feature livros (WP#2), chamada no injection_container.
void initLivros() {
  // Data
  sl.registerLazySingleton(() => LivroRemoteDataSource(sl()));
  sl.registerLazySingleton<LivroRepository>(() => LivroRepositoryImpl(sl(), cache: sl()));
  sl.registerLazySingleton(() => ExemplarRemoteDataSource(sl()));
  sl.registerLazySingleton<ExemplarRepository>(() => ExemplarRepositoryImpl(sl()));

  // Domain
  sl.registerLazySingleton(() => const ValidarIsbn());
  sl.registerLazySingleton(() => RegistarLivro(sl(), validarIsbn: sl()));
  sl.registerLazySingleton(() => AtualizarLivro(sl(), validarIsbn: sl()));
  sl.registerLazySingleton(() => SugerirAutores(sl()));
  sl.registerLazySingleton(() => ObterGeneros(sl()));
  sl.registerLazySingleton(() => ObterDadosIsbn(sl(), validarIsbn: sl()));
  sl.registerLazySingleton(() => PesquisarLivros(sl(), validarIsbn: sl()));
  sl.registerLazySingleton(() => ObterExemplares(sl()));
  sl.registerLazySingleton(() => RegistarExemplar(sl()));
  sl.registerLazySingleton(() => RetirarExemplar(sl()));
  sl.registerLazySingleton(() => ReporExemplar(sl()));
  sl.registerLazySingleton(() => ObterDetalheLivro(sl(), validarIsbn: sl()));
  sl.registerLazySingleton(() => ObservarDisponiveis(sl()));

  // Presentation: um Bloc novo cada vez que o formulário abre
  sl.registerFactory(
    () => LivroFormBloc(
      obterGeneros: sl(),
      obterDadosIsbn: sl(),
      registarLivro: sl(),
      sugerirAutores: sl(),
    ),
  );
  sl.registerFactory(() => PesquisaBloc(pesquisarLivros: sl(), obterGeneros: sl()));
  sl.registerFactory(() => DetalheLivroBloc(obterDetalhe: sl(), observarDisponiveis: sl()));
  sl.registerFactory(
    () => EditarLivroBloc(
      obterDetalhe: sl(),
      obterGeneros: sl(),
      atualizarLivro: sl(),
      obterDadosIsbn: sl(),
    ),
  );
  sl.registerFactory(
    () => ExemplaresBloc(
      obterExemplares: sl(),
      registarExemplar: sl(),
      retirarExemplar: sl(),
      reporExemplar: sl(),
    ),
  );
}
