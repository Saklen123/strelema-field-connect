import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onCreate(BlocBase<dynamic> bloc) {
    super.onCreate(bloc);

    if (kDebugMode) {
      debugPrint('[BLoC Created] ${bloc.runtimeType}');
    }
  }

  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);

    if (kDebugMode) {
      debugPrint(
        '[BLoC Event] ${bloc.runtimeType}: '
        '${event.runtimeType}',
      );
    }
  }

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);

    if (kDebugMode) {
      debugPrint(
        '[BLoC Transition] ${bloc.runtimeType}: '
        '${transition.currentState.runtimeType} '
        '-> ${transition.nextState.runtimeType}',
      );
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      debugPrint(
        '[BLoC Error] ${bloc.runtimeType}: '
        '${error.runtimeType}',
      );
    }

    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase<dynamic> bloc) {
    if (kDebugMode) {
      debugPrint('[BLoC Closed] ${bloc.runtimeType}');
    }

    super.onClose(bloc);
  }
}
