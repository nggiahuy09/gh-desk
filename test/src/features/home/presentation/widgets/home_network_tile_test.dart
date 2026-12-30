import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/home/presentation/widgets/home_tile_widget.dart';
import 'package:gh_deck/src/features/network/domain/entities/mobile_data_usage_entity.dart';
import 'package:gh_deck/src/features/network/domain/entities/network_speed_entity.dart';
import 'package:gh_deck/src/features/shell/presentation/views/shell_view.dart';

import '../../../../../helpers/app_fonts.dart';
import '../../../../../helpers/fake_battery_repo.dart';
import '../../../../../helpers/fake_clock_repo.dart';
import '../../../../../helpers/fake_feature_registry.dart';
import '../../../../../helpers/fake_hotspot_repo.dart';
import '../../../../../helpers/fake_locale_repo.dart';
import '../../../../../helpers/fake_network_repo.dart';
import '../../../../../helpers/fake_reminder_repo.dart';
import '../../../../../helpers/fake_water_repo.dart';
import '../../../../../helpers/fake_weather_repo.dart';
import '../../../../../helpers/test_screen.dart';

final _accessMissing = GDUsageAccessException(StateError('usageAccessDenied'), StackTrace.empty);
final _failure = GDUnknownException(StateError('channel-error'), StackTrace.empty);

// Goldens are compared on Linux only (CI); WIDGET_GUIDE says how to re-record them.
void main() {
  late FakeClockRepository clock;

  setUp(() {
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(const [], FakeFeatureRegistryRepository());
    clock = FakeClockRepository();
    registerClockRepository(clock);
    registerHotspotRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  testWidgets('shows the download and upload speed and the mobile data used', (tester) async {
    await _pumpHome(tester, FakeNetworkRepository());

    expect(_inTile('48.2 Mb/s ↓'), findsOneWidget);
    expect(_inTile('↑ 4.1'), findsOneWidget);
    expect(_inTile('Today\u00a01.4\u00a0GB · Month\u00a038\u00a0GB'), findsOneWidget);
  });

  testWidgets('follows each new speed and keeps the usage', (tester) async {
    final network = FakeNetworkRepository();
    await _pumpHome(tester, network);

    network.sendSpeed(const Right(NetworkSpeedEntity(downBitsPerSecond: 960000000, upBitsPerSecond: 0)));
    await tester.pumpAndSettle();

    expect(_inTile('960 Mb/s ↓'), findsOneWidget);
    expect(_inTile('↑ 0.0'), findsOneWidget);
    expect(_inTile('Today\u00a01.4\u00a0GB · Month\u00a038\u00a0GB'), findsOneWidget);
  });

  testWidgets('shows the usage while the first speed is not measured yet', (tester) async {
    await _pumpHome(tester, FakeNetworkRepository(firstSpeed: null));

    expect(_inTile('--'), findsOneWidget);
    expect(find.textContaining('↑'), findsNothing);
    expect(_inTile('Today\u00a01.4\u00a0GB · Month\u00a038\u00a0GB'), findsOneWidget);
  });

  testWidgets('a failed speed read takes only the speed away', (tester) async {
    await _pumpHome(tester, FakeNetworkRepository(firstSpeed: Left(_failure)));

    expect(_inTile('--'), findsOneWidget);
    expect(_inTile('Today\u00a01.4\u00a0GB · Month\u00a038\u00a0GB'), findsOneWidget);
  });

  testWidgets('small amounts show in MB', (tester) async {
    await _pumpHome(tester, FakeNetworkRepository(usage: const Right(MobileDataUsageEntity(monthBytes: 367001600, todayBytes: 0))));

    expect(_inTile('Today\u00a00\u00a0MB · Month\u00a0350\u00a0MB'), findsOneWidget);
  });

  testWidgets('a usage too long for one line breaks between today and the month, never inside an amount', (tester) async {
    const usage = MobileDataUsageEntity(monthBytes: 311427072, todayBytes: 311427072);
    await _pumpHome(tester, FakeNetworkRepository(usage: const Right(usage)));

    final caption = _inTile('Today\u00a0297\u00a0MB · Month\u00a0297\u00a0MB');
    final paragraph = tester.renderObject<RenderParagraph>(caption);
    final text = paragraph.text.toPlainText();
    expect(paragraph.getPositionForOffset(Offset(0.0, paragraph.size.height - 1.0)).offset, text.indexOf('Month'));
  });

  testWidgets('without usage access it says so and keeps the speed, then shows the usage once access is granted', (tester) async {
    final network = FakeNetworkRepository(usage: Left(_accessMissing));
    await _pumpHome(tester, network);

    expect(_inTile('48.2 Mb/s ↓'), findsOneWidget);
    expect(_inTile('Needs usage access'), findsOneWidget);
    await expectLater(find.byType(ShellView), matchesGoldenFile('goldens/home_network_access_missing.png'));

    network.answerUsage(designMobileDataUsage);
    clock.tick(designNow);
    await tester.pumpAndSettle();
    expect(_inTile('Today\u00a01.4\u00a0GB · Month\u00a038\u00a0GB'), findsOneWidget);
  });

  for (final (locale, accessMissing, unavailable) in [
    (const Locale('en'), 'Needs usage access', 'Data usage unavailable'),
    (const Locale('vi'), 'Cần quyền xem dung lượng', 'Không đọc được dung lượng'),
  ]) {
    testWidgets('tells missing access from a failed read in ${locale.languageCode}', (tester) async {
      final network = FakeNetworkRepository(usage: Left(_accessMissing));
      await _pumpHome(tester, network, locale: locale);
      expect(_inTile(accessMissing, locale: locale), findsOneWidget);

      network.failUsage(_failure);
      clock.tick(designNow);
      await tester.pumpAndSettle();
      expect(_inTile(unavailable, locale: locale), findsOneWidget);
    });
  }

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('the longest values fit on ${screen.name} in ${locale.languageCode}', (tester) async {
        const speed = NetworkSpeedEntity(downBitsPerSecond: 2400000000, upBitsPerSecond: 1200000000);
        const usage = MobileDataUsageEntity(monthBytes: 1072668082176, todayBytes: 1072668082176);
        await _pumpHome(
          tester,
          FakeNetworkRepository(firstSpeed: const Right(speed), usage: const Right(usage)),
          locale: locale,
          screen: screen,
        );

        expect(tester.takeException(), isNull);
        final value = find.textContaining('Mb/s ↓', findRichText: true);
        expect(tester.renderObject<RenderParagraph>(value).didExceedMaxLines, isFalse);
      });
    }
  }
}

// The text inside the network tile only; the value and its unit are one rich text.
Finder _inTile(String text, {Locale locale = const Locale('en')}) => find.descendant(
  of: find.widgetWithText(HomeTileWidget, lookupGDLocalizations(locale).homeNetworkTileLabel),
  matching: find.text(text, findRichText: true),
);

Future<void> _pumpHome(WidgetTester tester, FakeNetworkRepository network, {Locale locale = const Locale('en'), TestScreen screen = TestScreen.design}) async {
  registerNetworkRepository(network);
  setTestScreen(tester, screen);
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  await loadAppFonts(tester);
  await tester.pumpWidget(const GHDeckApp());
  await tester.pumpAndSettle();
}
