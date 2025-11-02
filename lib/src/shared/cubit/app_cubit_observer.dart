import 'dart:developer';
import 'package:bloc/bloc.dart';

/// Observer global pour tous les Cubits
/// Permet de logger les changements d'état pour faciliter le debugging
class AppCubitObserver extends BlocObserver {
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    log('🟢 Cubit créé: ${bloc.runtimeType}');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    log('🔄 ${bloc.runtimeType} | ${change.currentState.runtimeType} → ${change.nextState.runtimeType}');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    log('❌ Erreur dans ${bloc.runtimeType}: $error');
    log('Stack trace: $stackTrace');
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    log('🔴 Cubit fermé: ${bloc.runtimeType}');
  }
}
