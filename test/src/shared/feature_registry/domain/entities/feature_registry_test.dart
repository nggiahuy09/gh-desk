import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_registry.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_status_entity.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';

const _clock = FeatureModuleEntity(dependsOn: [], id: 'clock', enabledByDefault: true, title: _title);
const _notifications = FeatureModuleEntity(dependsOn: [], id: 'notifications', enabledByDefault: false, title: _title);
const _pcLink = FeatureModuleEntity(dependsOn: [], id: 'pcLink', enabledByDefault: true, title: _title);
const _pcClipboard = FeatureModuleEntity(dependsOn: ['pcLink'], id: 'pcClipboard', enabledByDefault: true, title: _title);
const _phoneNotifications = FeatureModuleEntity(
  dependsOn: [],
  id: 'phoneNotifications',
  enabledByDefault: true,
  title: _title,
  permissions: [PermissionKind.notificationAccess, PermissionKind.postNotifications],
);
const _notificationMirror = FeatureModuleEntity(dependsOn: ['phoneNotifications'], id: 'notificationMirror', enabledByDefault: true, title: _title);
const _pcClipboardHistory = FeatureModuleEntity(dependsOn: ['pcClipboard'], id: 'pcClipboardHistory', enabledByDefault: true, title: _title);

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
        expect(
          () => FeatureRegistry([FeatureModuleEntity(dependsOn: const [], id: id, enabledByDefault: true, title: _title)]),
          throwsArgumentError,
          reason: id,
        );
      }
    });

    test('rejects an id declared twice', () {
      expect(() => FeatureRegistry(const [_clock, FeatureModuleEntity(dependsOn: [], id: 'clock', enabledByDefault: false, title: _title)]), throwsArgumentError);
    });

    test('rejects a dependency that is unknown, declared later or the module itself', () {
      const selfDependent = FeatureModuleEntity(dependsOn: ['clock'], id: 'clock', enabledByDefault: true, title: _title);
      const unknownDependency = FeatureModuleEntity(dependsOn: ['weather'], id: 'clock', enabledByDefault: true, title: _title);

      expect(() => FeatureRegistry(const [unknownDependency]), throwsArgumentError);
      expect(() => FeatureRegistry(const [_pcClipboard, _pcLink]), throwsArgumentError);
      expect(() => FeatureRegistry(const [selfDependent]), throwsArgumentError);
    });
  });

  group('resolve', () {
    final registry = FeatureRegistry(const [_clock, _notifications, _pcLink, _pcClipboard, _pcClipboardHistory]);

    test('a module never switched uses its default', () {
      final statuses = registry.resolve(const {});

      expect(statuses, const [
        FeatureStatusEntity(module: _clock, isEnabled: true),
        FeatureStatusEntity(module: _notifications, isEnabled: false),
        FeatureStatusEntity(module: _pcLink, isEnabled: true),
        FeatureStatusEntity(module: _pcClipboard, isEnabled: true),
        FeatureStatusEntity(module: _pcClipboardHistory, isEnabled: true),
      ]);
      expect(statuses.map((status) => status.isActive), [true, false, true, true, true]);
    });

    test('a stored switch overrides the default either way', () {
      final statuses = registry.resolve(const {'clock': false, 'notifications': true});

      expect(statuses[0], const FeatureStatusEntity(module: _clock, isEnabled: false));
      expect(statuses[0].isActive, isFalse);
      expect(statuses[1], const FeatureStatusEntity(module: _notifications, isEnabled: true));
      expect(statuses[1].isActive, isTrue);
    });

    test('a disabled dependency blocks the whole chain below it but leaves their switches on', () {
      final statuses = registry.resolve(const {'pcLink': false});

      expect(statuses.sublist(2), const [
        FeatureStatusEntity(module: _pcLink, isEnabled: false),
        FeatureStatusEntity(module: _pcClipboard, isEnabled: true, blockedBy: _pcLink),
        FeatureStatusEntity(module: _pcClipboardHistory, isEnabled: true, blockedBy: _pcClipboard),
      ]);
      expect(statuses.sublist(2).map((status) => status.isActive), [false, false, false]);
    });

    test('a disabled middle module blocks only the modules below it', () {
      final statuses = registry.resolve(const {'pcClipboard': false});

      expect(statuses.sublist(2), const [
        FeatureStatusEntity(module: _pcLink, isEnabled: true),
        FeatureStatusEntity(module: _pcClipboard, isEnabled: false),
        FeatureStatusEntity(module: _pcClipboardHistory, isEnabled: true, blockedBy: _pcClipboard),
      ]);
    });

    test('a module switched off is still reported as blocked when its dependency is off', () {
      final statuses = registry.resolve(const {'pcLink': false, 'pcClipboard': false});

      expect(statuses[3], const FeatureStatusEntity(module: _pcClipboard, isEnabled: false, blockedBy: _pcLink));
    });

    test('flags for ids the registry does not declare are ignored', () {
      expect(registry.resolve(const {'removedFeature': true}), registry.resolve(const {}));
    });

    test('the statuses cannot be changed from outside', () {
      expect(() => registry.resolve(const {}).clear(), throwsUnsupportedError);
    });
  });

  group('permissions', () {
    final registry = FeatureRegistry(const [_clock, _phoneNotifications, _notificationMirror]);
    const granted = {PermissionKind.notificationAccess: PermissionStatus.granted, PermissionKind.postNotifications: PermissionStatus.granted};

    test('lists every permission some module needs', () {
      expect(registry.permissions, {PermissionKind.notificationAccess, PermissionKind.postNotifications});
      expect(FeatureRegistry(const [_clock]).permissions, isEmpty);
    });

    test('a module whose permissions are all granted is active', () {
      final statuses = registry.resolve(const {}, granted);

      expect(statuses.map((status) => status.isActive), [true, true, true]);
      expect(statuses[1].missingPermission, isNull);
    });

    test('the first permission not granted keeps the module off and blocks its dependents, whatever its switch', () {
      final statuses = registry.resolve(const {}, const {
        PermissionKind.notificationAccess: PermissionStatus.blocked,
        PermissionKind.postNotifications: PermissionStatus.denied,
      });

      expect(statuses[1], const FeatureStatusEntity(module: _phoneNotifications, isEnabled: true, missingPermission: PermissionKind.notificationAccess));
      expect(statuses[1].isActive, isFalse);
      expect(statuses[2].blockedBy, _phoneNotifications);
      expect(statuses[0].isActive, isTrue);
    });

    test('a permission that was not checked, or cannot be granted, counts as missing', () {
      expect(registry.resolve(const {})[1].missingPermission, PermissionKind.notificationAccess);
      expect(
        registry.resolve(const {}, const {
          PermissionKind.notificationAccess: PermissionStatus.granted,
          PermissionKind.postNotifications: PermissionStatus.unavailable,
        })[1].missingPermission,
        PermissionKind.postNotifications,
      );
    });

    test('a module switched off still reports the permission it is missing', () {
      expect(registry.resolve(const {'phoneNotifications': false})[1].missingPermission, PermissionKind.notificationAccess);
    });
  });
}

String _title(GDLocalizations strings) => 'Module';
