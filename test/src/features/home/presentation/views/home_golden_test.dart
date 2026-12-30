import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/app.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/features/shell/presentation/views/shell_view.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';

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

// Two module pages after Home, so the page indicator shows as on the design canvas.
const _notifications = FeatureModuleEntity(dependsOn: [], id: 'notifications', enabledByDefault: true, title: _title);
const _claude = FeatureModuleEntity(dependsOn: [], id: 'claude', enabledByDefault: true, title: _title);

// Goldens are compared on Linux only (CI); WIDGET_GUIDE says how to re-record them.
void main() {
  setUp(() {
    registerLocaleRepository(FakeLocaleRepository());
    registerFeatureRegistry(
      const [_notifications, _claude],
      FakeFeatureRegistryRepository(),
      null,
      {
        'notifications': (_) => const SizedBox(),
        'claude': (_) => const SizedBox(),
      },
    );
    registerClockRepository();
    registerHotspotRepository();
    registerNetworkRepository();
    registerReminderRepository();
    registerWaterRepository();
    registerWeatherRepositories();
    registerBatteryRepository();
  });

  for (final screen in TestScreen.values) {
    for (final locale in GDLocalizations.supportedLocales) {
      testWidgets('Home on ${screen.name} in ${locale.languageCode} matches the golden', (tester) async {
        setTestScreen(tester, screen);
        tester.platformDispatcher.localesTestValue = [locale];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await loadAppFonts(tester);

        await tester.pumpWidget(const GHDeckApp());
        await tester.pumpAndSettle();

        await expectLater(find.byType(ShellView), matchesGoldenFile('goldens/home_${screen.name}_${locale.languageCode}.png'));
      });
    }
  }
}

String _title(GDLocalizations strings) => strings.appTitle;
