import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/l10n/gd_strings.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_registry.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_status_entity.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/usecases/watch_feature_statuses_uc.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';
import 'package:logging/logging.dart';

import '../../../../../helpers/fake_permission_repo.dart';
import '../../../../../helpers/log_capture.dart';

const _pcLink = FeatureModuleEntity(dependsOn: [], id: 'pcLink', enabledByDefault: true, title: _title);
const _pcClipboard = FeatureModuleEntity(dependsOn: ['pcLink'], id: 'pcClipboard', enabledByDefault: true, title: _title);
const _weather = FeatureModuleEntity(dependsOn: [], id: 'weather', enabledByDefault: true, title: _title, permissions: [PermissionKind.location]);

final class _FakeRepository extends FeatureRegistryRepository {
  final flags = StreamController<Either<GDException, Map<String, bool>>>();
  List<String>? watchedIds;

  @override
  Stream<Either<GDException, Map<String, bool>>> watchEnabledFlags(List<String> ids) {
    watchedIds = ids;
    return flags.stream;
  }

  @override
  Future<Either<GDException, void>> setEnabled(String id, {required bool isEnabled}) => throw UnimplementedError();
}

void main() {
  test('watches the registry ids and resolves each change into statuses; a failure passes through', () async {
    final failure = GDUnknownException(StateError('disk'), StackTrace.empty);
    final repository = _FakeRepository();
    final results = <Either<GDException, List<FeatureStatusEntity>>>[];
    final subscription = WatchFeatureStatusesUseCase(
      FeatureRegistry(const [_pcLink, _pcClipboard]),
      repository,
      FakePermissionRepository.none(),
    ).execute(null).listen(results.add);
    addTearDown(subscription.cancel);

    repository.flags
      ..add(const Right({}))
      ..add(Left(failure))
      ..add(const Right({'pcLink': false}));
    await pumpEventQueue();

    expect(repository.watchedIds, ['pcLink', 'pcClipboard']);
    expect(results, hasLength(3));
    expect(results[0].toNullable(), const [
      FeatureStatusEntity(module: _pcLink, isEnabled: true),
      FeatureStatusEntity(module: _pcClipboard, isEnabled: true),
    ]);
    expect(results[1].getLeft().toNullable(), same(failure));
    expect(results[2].toNullable(), const [
      FeatureStatusEntity(module: _pcLink, isEnabled: false),
      FeatureStatusEntity(module: _pcClipboard, isEnabled: true, blockedBy: _pcLink),
    ]);
  });

  test('a permission change resolves the statuses again with the latest switches', () async {
    final repository = _FakeRepository();
    final permissions = FakePermissionRepository({PermissionKind.location: PermissionStatus.denied});
    final results = <List<FeatureStatusEntity>?>[];
    final subscription = WatchFeatureStatusesUseCase(
      FeatureRegistry(const [_weather]),
      repository,
      permissions,
    ).execute(null).listen((result) => results.add(result.toNullable()));
    addTearDown(subscription.cancel);

    repository.flags.add(const Right({'weather': true}));
    await pumpEventQueue();
    permissions.setStatus(PermissionKind.location, PermissionStatus.granted);
    await pumpEventQueue();

    expect(results, const [
      [FeatureStatusEntity(module: _weather, isEnabled: true, missingPermission: PermissionKind.location)],
      [FeatureStatusEntity(module: _weather, isEnabled: true)],
    ]);
  });

  test('a failed permission check stops only the modules that need a permission, and is logged', () async {
    final records = captureLogs();
    final failure = GDUnknownException(StateError('platform'), StackTrace.empty);
    final repository = _FakeRepository();
    final result = WatchFeatureStatusesUseCase(
      FeatureRegistry(const [_pcLink, _weather]),
      repository,
      FakePermissionRepository(const {}, failure: failure),
    ).execute(null).first;

    repository.flags.add(const Right({}));

    expect((await result).toNullable(), const [
      FeatureStatusEntity(module: _pcLink, isEnabled: true),
      FeatureStatusEntity(module: _weather, isEnabled: true, missingPermission: PermissionKind.location),
    ]);
    final record = records.singleWhere((record) => record.level == Level.WARNING);
    expect(record.message, 'Permission check failed; modules needing a permission stay off');
    expect(record.error, failure.error);
  });
}

String _title(GDLocalizations strings) => 'Module';
