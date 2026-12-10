import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_kind_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/entities/permission_status_enum.dart';
import 'package:gh_deck/src/shared/permissions/domain/repositories/permission_repo.dart';

// Statuses kept in memory, unavailable when not given; watchers see every change, as after a resume.
final class FakePermissionRepository extends PermissionRepository {
  FakePermissionRepository(Map<PermissionKind, PermissionStatus> statuses, {GDException? actionFailure, GDException? failure})
    : _statuses = Map.of(statuses),
      _actionFailure = actionFailure,
      _failure = failure;

  // Nothing granted, every kind unavailable.
  FakePermissionRepository.none() : this(const {});

  final List<PermissionKind> _openedSettings = [];
  final Map<PermissionKind, PermissionStatus> _requestResults = {};
  final List<PermissionKind> _requests = [];
  final Map<PermissionKind, PermissionStatus> _statuses;
  // Requests and opening settings fail with it when set; checks still work.
  final GDException? _actionFailure;
  // Every call fails with it when set.
  final GDException? _failure;
  final _changes = StreamController<void>.broadcast();

  List<PermissionKind> get openedSettings => List.unmodifiable(_openedSettings);

  List<PermissionKind> get requests => List.unmodifiable(_requests);

  // What the system pop-up answers for this kind; without one the status stays as it is.
  void answerRequest(PermissionKind kind, PermissionStatus status) => _requestResults[kind] = status;

  // As if the user changed it in system Settings and came back.
  void setStatus(PermissionKind kind, PermissionStatus status) {
    _statuses[kind] = status;
    _changes.add(null);
  }

  @override
  Future<Either<GDException, Map<PermissionKind, PermissionStatus>>> check(Set<PermissionKind> kinds) async {
    final failure = _failure;
    if (failure != null) return Left(failure);
    return Right({for (final kind in kinds) kind: _statuses[kind] ?? PermissionStatus.unavailable});
  }

  @override
  Stream<Either<GDException, Map<PermissionKind, PermissionStatus>>> watch(Set<PermissionKind> kinds) async* {
    yield await check(kinds);
    yield* _changes.stream.asyncMap((_) => check(kinds));
  }

  @override
  Future<Either<GDException, PermissionStatus>> request(PermissionKind kind) async {
    _requests.add(kind);
    final failure = _failure ?? _actionFailure;
    if (failure != null) return Left(failure);
    final status = _requestResults[kind] ?? _statuses[kind] ?? PermissionStatus.unavailable;
    setStatus(kind, status);
    return Right(status);
  }

  @override
  Future<Either<GDException, void>> openSettings(PermissionKind kind) async {
    _openedSettings.add(kind);
    final failure = _failure ?? _actionFailure;
    return failure == null ? const Right(null) : Left(failure);
  }
}

// What GDInjection provides as the permission gate; reset after the test.
void registerPermissionRepository(FakePermissionRepository repository) {
  getIt.registerSingleton<PermissionRepository>(repository);
  addTearDown(getIt.reset);
}
