import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_module_entity.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/entities/feature_registry.dart';
import 'package:gh_deck/src/shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import 'package:gh_deck/src/shared/feature_registry/presentation/feature_pages.dart';
import 'package:gh_deck/src/shared/permissions/domain/repositories/permission_repo.dart';

import 'fake_permission_repo.dart';

// Stored switches kept in memory; a successful write emits the new flags like the real settings table does.
final class FakeFeatureRegistryRepository extends FeatureRegistryRepository {
  FakeFeatureRegistryRepository([this._writeFailure]);

  // Every write fails with it when set.
  final GDException? _writeFailure;
  final _stored = <String, bool>{};
  final _writes = <(String, bool)>[];
  final _changes = StreamController<Either<GDException, Map<String, bool>>>.broadcast();

  List<(String, bool)> get writes => List.unmodifiable(_writes);

  void emitFailure(GDException failure) => _changes.add(Left(failure));

  void emitStored() => _changes.add(Right(Map.of(_stored)));

  @override
  Stream<Either<GDException, Map<String, bool>>> watchEnabledFlags(List<String> ids) async* {
    yield Right(Map.of(_stored));
    yield* _changes.stream;
  }

  @override
  Future<Either<GDException, void>> setEnabled(String id, {required bool isEnabled}) async {
    _writes.add((id, isEnabled));
    final failure = _writeFailure;
    if (failure != null) return Left(failure);
    _stored[id] = isEnabled;
    emitStored();
    return const Right(null);
  }
}

// What GDInjection provides to the Settings and shell blocs, with these modules, pages and repositories; reset after the test.
// Without a permission repository every permission reads as unavailable.
void registerFeatureRegistry(
  List<FeatureModuleEntity> modules,
  FakeFeatureRegistryRepository repository, [
  FakePermissionRepository? permissions,
  Map<String, Widget Function(BuildContext context)> pages = const {},
]) {
  getIt.registerSingleton<PermissionRepository>(permissions ?? FakePermissionRepository.none());
  registerFeatureModules(modules, repository, pages);
}

// The same without a permission repository, for tests that register their own.
void registerFeatureModules(List<FeatureModuleEntity> modules, FakeFeatureRegistryRepository repository, [Map<String, Widget Function(BuildContext context)> pages = const {}]) {
  final registry = FeatureRegistry(modules);
  getIt
    ..registerSingleton(registry)
    ..registerSingleton<FeatureRegistryRepository>(repository)
    ..registerSingleton(FeaturePages(registry, pages));
  addTearDown(getIt.reset);
}
