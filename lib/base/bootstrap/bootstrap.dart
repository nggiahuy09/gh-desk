import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../di/injection.dart';
import '../define/theme/gd_fonts.dart';
import '../gateway/display/gd_display_service.dart';
import '../gateway/foreground/gd_foreground_service.dart';
import '../logging/gd_bloc_observer.dart';
import '../logging/gd_logging.dart';

final _log = Logger('Bootstrap');

// Binding and runApp must share one zone, or Flutter warns about a zone mismatch.
void bootstrap(Widget Function() builder) {
  unawaited(
    runZonedGuarded(() async {
      WidgetsFlutterBinding.ensureInitialized();
      GDLogging.init();
      GDFonts.init();
      installGlobalErrorHandlers();
      Bloc.observer = const GDBlocObserver();
      GDInjection.inject();
      _log.info('Starting GH Deck');
      await GDDisplayService().start();
      runApp(builder.call());
      if (const bool.fromEnvironment('GHD_FOREGROUND_SMOKE_TEST')) {
        final isVietnamese = PlatformDispatcher.instance.locale.languageCode == 'vi';
        await GDForegroundService().start(
          channelName: isVietnamese ? 'Dịch vụ chạy nền' : 'Background service',
          notificationText: isVietnamese ? 'GH Deck đang chạy nền' : 'GH Deck is running in the background',
          stopLabel: isVietnamese ? 'Dừng' : 'Stop',
        );
      }
    }, reportZoneError),
  );
}

void installGlobalErrorHandlers() {
  FlutterError.onError = reportFlutterError;
  PlatformDispatcher.instance.onError = reportPlatformError;
}

@visibleForTesting
void reportFlutterError(FlutterErrorDetails details) {
  final context = details.context?.toDescription();
  final message = context == null ? details.exceptionAsString() : '${details.exceptionAsString()} ($context)';
  _log.log(details.silent ? Level.WARNING : Level.SEVERE, 'Flutter error: $message', details.exception, details.stack);
}

@visibleForTesting
bool reportPlatformError(Object error, StackTrace stack) {
  _log.severe('Uncaught platform error', error, stack);
  return true; // Handled: the engine won't report it again.
}

@visibleForTesting
void reportZoneError(Object error, StackTrace stack) => _log.severe('Uncaught zone error', error, stack);
