import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/features/livros/data/models/exemplar_model.dart';
import 'package:biblioteca/features/livros/domain/entities/exemplar.dart';

/// Fala com o Supabase: tabela `exemplares` e funções do 0008.
class ExemplarRemoteDataSource {
  const ExemplarRemoteDataSource(this.client);
  final SupabaseClient client;

  Future<List<Exemplar>> obterExemplares(String isbn) async {
    final linhas = await client
        .from('exemplares')
        .select(ExemplarModel.colunas)
        .eq('isbn', isbn)
        .order('codigo');
    return linhas.map(ExemplarModel.fromJson).toList();
  }

  Future<String> registar(String isbn, EstadoConservacao conservacao) async {
    final codigo = await client.rpc('registar_exemplar', params: {
      'p_isbn': isbn,
      'p_conservacao': conservacao.valor,
    });
    return codigo as String;
  }

  Future<int> retirar(String codigo, String motivo) async {
    final reservas = await client.rpc('retirar_exemplar', params: {
      'p_codigo': codigo,
      'p_motivo': motivo,
    });
    return (reservas as num).toInt();
  }

  Future<void> repor(String codigo, EstadoConservacao conservacao) async {
    await client.rpc('repor_exemplar', params: {
      'p_codigo': codigo,
      'p_conservacao': conservacao.valor,
    });
  }
}
