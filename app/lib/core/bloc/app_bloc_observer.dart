import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

/// Observa todos os Blocs/Cubits da app (como o CounterObserver dos labs).
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    debugPrint('${bloc.runtimeType} $change');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    debugPrint('${bloc.runtimeType} erro: $error');
    super.onError(bloc, error, stackTrace);
  }
}
