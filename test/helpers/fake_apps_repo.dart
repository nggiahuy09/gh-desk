import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/apps/domain/entities/installed_app_entity.dart';
import 'package:gh_deck/src/features/apps/domain/repositories/apps_repo.dart';

// A 1×1 PNG.
final Uint8List appIcon = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

InstalledAppEntity installedApp(String label) => InstalledAppEntity(activityName: '.Main', label: label, packageName: 'com.example.${label.toLowerCase()}');

// Answers with what the test sets; a failure set replaces that answer until it is cleared.
final class FakeAppsRepository extends AppsRepository {
  FakeAppsRepository(List<String> labels) : apps = [for (final label in labels) installedApp(label)];

  final List<String> _iconRequests = [];
  final List<String> _opened = [];

  List<InstalledAppEntity> apps;
  GDException? iconFailure;
  GDException? listFailure;
  GDException? openFailure;

  List<String> get iconRequests => List.unmodifiable(_iconRequests);

  List<String> get opened => List.unmodifiable(_opened);

  @override
  Future<Either<GDException, List<InstalledAppEntity>>> getApps() async => _answer(listFailure, apps);

  @override
  Future<Either<GDException, Uint8List>> getIcon(InstalledAppEntity app, int sizePx) async {
    _iconRequests.add(app.label);
    return _answer(iconFailure, appIcon);
  }

  @override
  Future<Either<GDException, void>> open(InstalledAppEntity app) async {
    _opened.add(app.label);
    return _answer(openFailure, null);
  }

  Either<GDException, T> _answer<T>(GDException? failure, T value) => failure == null ? Right(value) : Left(failure);
}

// What GDInjection provides to the AppsBloc; reset after the test.
void registerAppsRepository(FakeAppsRepository repository) {
  getIt.registerSingleton<AppsRepository>(repository);
  addTearDown(getIt.reset);
}
