import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/features/livros/data/models/dados_isbn_model.dart';
import 'package:biblioteca/features/livros/data/models/detalhe_livro_model.dart';
import 'package:biblioteca/features/livros/data/models/genero_model.dart';
import 'package:biblioteca/features/livros/data/models/livro_model.dart';
import 'package:biblioteca/features/livros/data/models/livro_resumo_model.dart';
import 'package:biblioteca/features/livros/domain/entities/autor.dart';
import 'package:biblioteca/features/livros/domain/entities/dados_isbn.dart';
import 'package:biblioteca/features/livros/domain/entities/detalhe_livro.dart';
import 'package:biblioteca/features/livros/domain/entities/genero.dart';
import 'package:biblioteca/features/livros/domain/entities/livro.dart';
import 'package:biblioteca/features/livros/domain/entities/livro_resumo.dart';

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

  /// Função `sugerir_autores` (0011).
  Future<List<Autor>> sugerirAutores(String nome) async {
    final linhas = await client.rpc('sugerir_autores', params: {'p_nome': nome}) as List;
    return [
      for (final l in linhas.cast<Map<String, dynamic>>())
        Autor(id: (l['id'] as num).toInt(), nome: l['nome'] as String),
    ];
  }

  /// Função `atualizar_livro` (0010). Devolve a versão nova do livro.
  Future<DateTime> atualizar(String isbnAtual, Livro livro) async {
    final versao = await client.rpc(
      'atualizar_livro',
      params: LivroModel.paramsAtualizacao(isbnAtual, livro),
    );
    return DateTime.parse(versao as String);
  }

  /// Edge Function `obter-dados-isbn` (US7). Lança FunctionException se falhar.
  Future<DadosIsbn> obterDadosIsbn(String isbn) async {
    final resposta = await client.functions.invoke('obter-dados-isbn', body: {'isbn': isbn});
    return DadosIsbnModel.fromJson(resposta.data as Map<String, dynamic>);
  }

  /// Função `pesquisar_livros` (0007). Funciona sem sessão (RN-11.5).
  Future<List<LivroResumo>> pesquisar({
    String? texto,
    int? generoId,
    required int limite,
    required int desvio,
  }) async {
    final linhas = await client.rpc('pesquisar_livros', params: {
      'p_texto': texto,
      'p_genero': generoId,
      'p_limite': limite,
      'p_desvio': desvio,
    }) as List;
    return [for (final l in linhas) LivroResumoModel.fromJson(l as Map<String, dynamic>)];
  }

  /// O livro e o nº de disponíveis (0009). Funciona sem sessão (RN-10.1).
  Future<DetalheLivro?> obterDetalhe(String isbn) async {
    final linha = await client
        .from('livros')
        .select(DetalheLivroModel.colunas)
        .eq('isbn', isbn)
        .maybeSingle();
    return linha == null ? null : DetalheLivroModel.fromJson(linha);
  }

  /// Supabase Realtime na tabela `disponibilidade_livros`, só para este ISBN.
  /// O canal fecha quando ninguém está a ouvir (o ecrã fechou).
  Stream<int> observarDisponiveis(String isbn) {
    late final RealtimeChannel canal;
    final controlo = StreamController<int>(
      onCancel: () async {
        await client.removeChannel(canal);
      },
    );

    canal = client
        .channel('disponibilidade:$isbn')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'disponibilidade_livros',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'isbn',
            value: isbn,
          ),
          callback: (mudanca) {
            final n = mudanca.newRecord['exemplares_disponiveis'];
            controlo.add(n is num ? n.toInt() : 0);
          },
        )
        .subscribe();

    return controlo.stream;
  }
}
