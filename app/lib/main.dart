import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:biblioteca/app.dart';
import 'package:biblioteca/core/bloc/app_bloc_observer.dart';
import 'package:biblioteca/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lê o SUPABASE_URL e a SUPABASE_ANON_KEY do ficheiro app/.env (fora do Git)
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  await setupDependencies();
  Bloc.observer = const AppBlocObserver();

  runApp(const BibliotecaApp());
}
