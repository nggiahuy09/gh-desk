import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../di/di.dart';
import '../../di/injection.dart';
import '../../l10n/gd_strings.dart';
import '../../src/shared/locale/domain/repositories/locale_repo.dart';
import '../../src/shared/locale/domain/usecases/watch_locale_preference_uc.dart';
import '../define/theme/gd_fonts.dart';
import '../gateway/display/gd_display_service.dart';
import '../gateway/foreground/gd_foreground_service.dart';
import '../gateway/foreground/gd_foreground_task.dart';
import '../gateway/notification/gd_notification_service.dart';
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
      GDForegroundService.initializeStatusPort();
      _log.info('Starting GH Deck');
      await GDDisplayService().start();
      runApp(builder.call());
      if (isForegroundServiceEnabled) {
        await _startForegroundSmokeTest();
      }
    }, reportZoneError),
  );
}

Future<void> _startForegroundSmokeTest() async {
  final notifications = getIt.get<GDNotificationService>();
  if (!notifications.isSupported) return;

  await WidgetsBinding.instance.endOfFrame;
  if (!await notifications.areEnabled() && !await notifications.requestPermission()) {
    _log.warning('Enable GH Deck notifications in Android settings before running the foreground service smoke test.');
    return;
  }

  final preference = await WatchLocalePreferenceUseCase(getIt.get<LocaleRepository>()).execute(null).first;
  final languageCode = preference.fold((_) => null, (value) => value.languageCode);
  final locale = languageCode == null ? basicLocaleListResolution(PlatformDispatcher.instance.locales, GDLocalizations.supportedLocales) : Locale(languageCode);
  final strings = lookupGDLocalizations(locale);
  await GDForegroundService().start(
    channelName: strings.foregroundNotificationChannelName,
    notificationText: strings.foregroundNotificationBody,
    stopLabel: strings.foregroundNotificationStopAction,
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
