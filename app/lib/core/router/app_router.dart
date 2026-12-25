import 'package:flutter/material.dart';

/// Nomes das rotas. Cada WP acrescenta aqui as suas.
class AppRotas {
  const AppRotas._();

  static const entrar = '/entrar';
  static const registar = '/registar';
}

/// Gera a página de cada rota (MaterialApp.onGenerateRoute).
class AppRouter {
  const AppRouter._();

  static Route<dynamic> gerarRota(RouteSettings settings) {
    switch (settings.name) {
      // Exemplo (o Diogo acrescenta no card 23):
      // case AppRotas.entrar:
      //   return MaterialPageRoute(settings: settings, builder: (_) => const EntrarPage());
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const _PaginaNaoEncontrada(),
        );
    }
  }
}

class _PaginaNaoEncontrada extends StatelessWidget {
  const _PaginaNaoEncontrada();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const Center(child: Text('Página não encontrada.')),
    );
  }
}
