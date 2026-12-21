import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/keep_alive_api.g.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/onboarding/data/datasources/keep_alive_platform_datasrc.dart';
import 'package:gh_deck/src/features/onboarding/data/repositories/keep_alive_repo_impl.dart';
import 'package:gh_deck/src/features/onboarding/domain/repositories/keep_alive_repo.dart';
import 'package:gh_deck/src/features/onboarding/presentation/views/keep_alive_page.dart';

import '../../../../../helpers/test_screen.dart';

const _channelPrefix = 'dev.flutter.pigeon.gh_deck.KeepAliveApi';

void main() {
  setUp(() {
    getIt
      ..registerLazySingleton(KeepAlivePlatformDatasource.new)
      ..registerLazySingleton<KeepAliveRepository>(KeepAliveRepositoryImpl.new);
  });

  tearDown(getIt.reset);

  testWidgets('retries the failed action and refreshes battery status on resume', (tester) async {
    setTestScreen(tester, TestScreen.tablet);
    final confirmedSteps = {KeepAliveStep.backgroundActivity, KeepAliveStep.recentsLock};
    var batteryExempt = false;

    _mock(
      tester,
      'read',
      (_) => KeepAliveStatus(
        isColorOs: true,
        isBatteryExempt: batteryExempt,
        isIntroDismissed: false,
        confirmedSteps: confirmedSteps.toList(),
      ),
    );
    var autoStartAttempts = 0;
    _mock(tester, 'openAutoStartSettings', (_) {
      autoStartAttempts++;
      return autoStartAttempts == 1 ? PlatformException(code: 'temporarily-unavailable') : false;
    });
    var confirmAttempts = 0;
    _mock(tester, 'setConfirmation', (message) {
      final arguments = message! as List<Object?>;
      expect(arguments, [KeepAliveStep.autoStart, KeepAliveConfirmation.confirmed]);
      confirmAttempts++;
      if (confirmAttempts == 1) return PlatformException(code: 'temporarily-unavailable');
      confirmedSteps.add(KeepAliveStep.autoStart);
      return null;
    });

    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: GDLocalizations.localizationsDelegates,
        supportedLocales: GDLocalizations.supportedLocales,
        locale: Locale('en'),
        home: KeepAlivePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Do this later'), findsOneWidget);
    await tester.tap(find.text('Open auto launch settings'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(autoStartAttempts, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(autoStartAttempts, 2);
    expect(find.text('Retry'), findsNothing);
    expect(find.textContaining('search for Auto launch'), findsOneWidget);

    await tester.tap(find.text('Auto launch'));
    await tester.pumpAndSettle();
    expect(confirmAttempts, 1);
    expect(confirmedSteps, isNot(contains(KeepAliveStep.autoStart)));

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(confirmAttempts, 2);
    expect(tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, 'Auto launch')).value, isTrue);
    expect(find.text('Do this later'), findsOneWidget);

    batteryExempt = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Battery optimization is off for GH Deck.'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });
}

void _mock(WidgetTester tester, String method, Object? Function(Object?) reply) {
  final channel = BasicMessageChannel<Object?>('$_channelPrefix.$method', KeepAliveApi.pigeonChannelCodec);
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(channel, (message) async {
    final result = reply.call(message);
    return result is PlatformException ? <Object?>[result.code, result.message, result.details] : <Object?>[result];
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler(channel, null));
}
