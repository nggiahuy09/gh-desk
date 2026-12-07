import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

final class GDBlocObserver extends BlocObserver {
  const GDBlocObserver();

  static final _log = Logger('Bloc');

  // Event-handler exceptions are also rethrown by bloc, so the zone handler logs them a second time.
  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    _log.severe('${bloc.runtimeType} failed', error, stackTrace);
    super.onError(bloc, error, stackTrace);
  }
}
