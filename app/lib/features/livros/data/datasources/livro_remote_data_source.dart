import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/features/livros/data/models/dados_isbn_model.dart';
import 'package:biblioteca/features/livros/data/models/genero_model.dart';
import 'package:biblioteca/features/livros/data/models/livro_model.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';

/// Fala com o Supabase: tabela `generos` e função `registar_livro` (RPC).
class LivroRemoteDataSource {
  const LivroRemoteDataSource(this.client);
  final SupabaseClient client;

  Future<List<Genero>> obterGeneros() async {
    final linhas = await client.from('generos').select('id, nome').order('nome');
    return linhas.map(GeneroModel.fromJson).toList();
  }

  /// Livro + autores + géneros numa só transação, no servidor (0006).
  /// Devolve o ISBN guardado. Lança PostgrestException se o servidor recusar.
  Future<String> registar(Livro livro) async {
    final isbn = await client.rpc('registar_livro', params: LivroModel.paramsRegisto(livro));
    return isbn as String;
  }

  /// Edge Function `obter-dados-isbn` (US7). Lança FunctionException se falhar.
  Future<DadosIsbn> obterDadosIsbn(String isbn) async {
    final resposta = await client.functions.invoke('obter-dados-isbn', body: {'isbn': isbn});
    return DadosIsbnModel.fromJson(resposta.data as Map<String, dynamic>);
  }
}
