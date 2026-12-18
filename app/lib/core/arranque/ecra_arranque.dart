import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/core/di/injection_container.dart';

/// Ecrã PROVISÓRIO do card 22: só confirma que a app liga ao Supabase do grupo.
/// O Diogo substitui-o pelo AuthGate no card 23 e apaga a pasta core/arranque.
class EcraArranque extends StatefulWidget {
  const EcraArranque({super.key});

  @override
  State<EcraArranque> createState() => _EcraArranqueState();
}

class _EcraArranqueState extends State<EcraArranque> {
  late final Future<int> _ligacao = _testarLigacao();

  Future<int> _testarLigacao() async {
    final linhas = await sl<SupabaseClient>().from('regulamento').select('id');
    return linhas.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biblioteca')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: FutureBuilder<int>(
            future: _ligacao,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const CircularProgressIndicator();
              }
              if (snapshot.hasError) {
                return Text(
                  'Sem ligação ao Supabase:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                );
              }
              return Text(
                'Ligado ao Supabase ✔\nRegulamento: ${snapshot.data} linha(s) visíveis',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              );
            },
          ),
        ),
      ),
    );
  }
}
