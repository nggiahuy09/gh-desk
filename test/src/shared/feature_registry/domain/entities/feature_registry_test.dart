import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_registry.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_status_entity.dart';

const _clock = FeatureModuleEntity([], 'clock', enabledByDefault: true);
const _notifications = FeatureModuleEntity([], 'notifications', enabledByDefault: false);
const _pcLink = FeatureModuleEntity([], 'pcLink', enabledByDefault: true);
const _pcClipboard = FeatureModuleEntity(['pcLink'], 'pcClipboard', enabledByDefault: true);
const _pcClipboardHistory = FeatureModuleEntity(['pcClipboard'], 'pcClipboardHistory', enabledByDefault: true);

void main() {
  group('construction', () {
    test('keeps the modules and their ids in declaration order', () {
      final registry = FeatureRegistry(const [_clock, _notifications, _pcLink]);

      expect(registry.modules, [_clock, _notifications, _pcLink]);
      expect(registry.ids, ['clock', 'notifications', 'pcLink']);
    });

    test('an empty registry is valid and resolves to no statuses', () {
      final registry = FeatureRegistry(const []);

      expect(registry.ids, isEmpty);
      expect(registry.resolve(const {'clock': true}), isEmpty);
    });

    test('the module list cannot be changed from outside', () {
      final modules = [_clock];
      final registry = FeatureRegistry(modules);
      modules.add(_pcLink);

      expect(registry.ids, ['clock']);
      expect(() => registry.modules.add(_pcLink), throwsUnsupportedError);
      expect(() => registry.ids.add('pcLink'), throwsUnsupportedError);
      expect(() => _pcClipboard.dependsOn.add('clock'), throwsUnsupportedError);
    });

    test('rejects an id that is not lowerCamelCase', () {
      for (final id in ['', 'Clock', 'pc_link', 'pc.link', 'pc-link', '1clock']) {
        expect(() => FeatureRegistry([FeatureModuleEntity(const [], id, enabledByDefault: true)]), throwsArgumentError, reason: id);
      }
    });

    test('rejects an id declared twice', () {
      expect(() => FeatureRegistry(const [_clock, FeatureModuleEntity([], 'clock', enabledByDefault: false)]), throwsArgumentError);
    });

    test('rejects a dependency that is unknown, declared later or the module itself', () {
      const selfDependent = FeatureModuleEntity(['clock'], 'clock', enabledByDefault: true);
      const unknownDependency = FeatureModuleEntity(['weather'], 'clock', enabledByDefault: true);

      expect(() => FeatureRegistry(const [unknownDependency]), throwsArgumentError);
      expect(() => FeatureRegistry(const [_pcClipboard, _pcLink]), throwsArgumentError);
      expect(() => FeatureRegistry(const [selfDependent]), throwsArgumentError);
    });
  });

  group('resolve', () {
    final registry = FeatureRegistry(const [_clock, _notifications, _pcLink, _pcClipboard, _pcClipboardHistory]);

    test('a module never switched uses its default', () {
      expect(registry.resolve(const {}), const [
        FeatureStatusEntity(_clock, isActive: true, isEnabled: true),
        FeatureStatusEntity(_notifications, isActive: false, isEnabled: false),
        FeatureStatusEntity(_pcLink, isActive: true, isEnabled: true),
        FeatureStatusEntity(_pcClipboard, isActive: true, isEnabled: true),
        FeatureStatusEntity(_pcClipboardHistory, isActive: true, isEnabled: true),
      ]);
    });

    test('a stored switch overrides the default either way', () {
      final statuses = registry.resolve(const {'clock': false, 'notifications': true});

      expect(statuses[0], const FeatureStatusEntity(_clock, isActive: false, isEnabled: false));
      expect(statuses[1], const FeatureStatusEntity(_notifications, isActive: true, isEnabled: true));
    });

    test('a disabled dependency stops the whole chain below it but leaves their switches on', () {
      final statuses = registry.resolve(const {'pcLink': false});

      expect(statuses.sublist(2), const [
        FeatureStatusEntity(_pcLink, isActive: false, isEnabled: false),
        FeatureStatusEntity(_pcClipboard, isActive: false, isEnabled: true),
        FeatureStatusEntity(_pcClipboardHistory, isActive: false, isEnabled: true),
      ]);
    });

    test('a disabled middle module stops only the modules below it', () {
      final statuses = registry.resolve(const {'pcClipboard': false});

      expect(statuses.sublist(2), const [
        FeatureStatusEntity(_pcLink, isActive: true, isEnabled: true),
        FeatureStatusEntity(_pcClipboard, isActive: false, isEnabled: false),
        FeatureStatusEntity(_pcClipboardHistory, isActive: false, isEnabled: true),
      ]);
    });

    test('flags for ids the registry does not declare are ignored', () {
      expect(registry.resolve(const {'removedFeature': true}), registry.resolve(const {}));
    });

    test('the statuses cannot be changed from outside', () {
      expect(() => registry.resolve(const {}).clear(), throwsUnsupportedError);
    });
  });
}
