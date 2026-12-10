import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/repository/gd_repository.dart';
import '../../../../../di/di.dart';
import '../../domain/entities/permission_kind_enum.dart';
import '../../domain/entities/permission_status_enum.dart';
import '../../domain/repositories/permission_repo.dart';
import '../datasources/permission_platform_datasrc.dart';

final class PermissionRepositoryImpl extends PermissionRepository with GDRepository {
  final PermissionPlatformDatasources _platform = getIt.get<PermissionPlatformDatasources>();
  final _rechecks = StreamController<void>.broadcast();

  // The user grants or revokes a permission in system Settings while the app is away, so every resume checks again.
  AppLifecycleListener? _lifecycleListener;

  @override
  Future<Either<GDException, Map<PermissionKind, PermissionStatus>>> check(Set<PermissionKind> kinds) => guard(() => _statusesOf(kinds));

  // One check now and one per recheck, each guarded on its own, so a failure is a Left and the next recheck still runs.
  @override
  Stream<Either<GDException, Map<PermissionKind, PermissionStatus>>> watch(Set<PermissionKind> kinds) {
    _lifecycleListener ??= AppLifecycleListener(onResume: _recheck);
    return Stream<void>.multi(_triggerNowAndOnRecheck).asyncMap((_) => check(kinds));
  }

  @override
  Future<Either<GDException, PermissionStatus>> request(PermissionKind kind) => guard(() async {
    final datasource = _platform.of(kind);
    if (datasource == null) return PermissionStatus.unavailable;
    final status = await datasource.request();
    _recheck();
    return status;
  });

  @override
  Future<Either<GDException, void>> openSettings(PermissionKind kind) => guard(() async => _platform.of(kind)?.openSettings());

  void _recheck() => _rechecks.add(null);

  void _triggerNowAndOnRecheck(MultiStreamController<void> controller) {
    controller
      ..add(null)
      ..onCancel = _rechecks.stream.listen(controller.add).cancel;
  }

  Future<Map<PermissionKind, PermissionStatus>> _statusesOf(Set<PermissionKind> kinds) async => {
    for (final kind in kinds) kind: await _platform.of(kind)?.check() ?? PermissionStatus.unavailable,
  };
}
