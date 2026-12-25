import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:biblioteca/core/arranque/ecra_arranque.dart';
import 'package:biblioteca/core/router/app_router.dart';
import 'package:biblioteca/core/theme/app_theme.dart';

class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Biblioteca',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      darkTheme: AppTheme.escuro,
      // Interface em português de Portugal (RNF-U08): datas, botões dos diálogos, etc.
      locale: const Locale('pt', 'PT'),
      supportedLocales: const [Locale('pt', 'PT')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      onGenerateRoute: AppRouter.gerarRota,
      // Provisório: o Diogo troca por AuthGate() no card 23
      home: const EcraArranque(),
    );
  }
}
