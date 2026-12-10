import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_registry.dart';
import 'package:gh_deck/src/shared/feature_registry/presentation/feature_pages.dart';

const _clock = FeatureModuleEntity(dependsOn: [], id: 'clock', enabledByDefault: true, title: _title);
const _battery = FeatureModuleEntity(dependsOn: [], id: 'battery', enabledByDefault: true, title: _title);

void main() {
  final registry = FeatureRegistry(const [_clock, _battery]);

  test('lists the modules that have a page and gives each one its builder', () {
    final builders = <String, Widget Function(BuildContext context)>{'clock': (_) => const SizedBox()};
    final pages = FeaturePages(registry, builders);

    expect(pages.moduleIds, {'clock'});
    expect(pages.builderOf('clock'), same(builders['clock']));
    expect(pages.builderOf('battery'), isNull);
  });

  test('a page for a module not in the registry throws', () {
    expect(() => FeaturePages(registry, {'weather': (_) => const SizedBox()}), throwsA(isA<ArgumentError>().having((error) => error.invalidValue, 'invalidValue', 'weather')));
  });
}

String _title(GDLocalizations strings) => strings.appTitle;
