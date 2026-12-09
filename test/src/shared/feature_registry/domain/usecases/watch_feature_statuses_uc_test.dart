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

const _pcLink = FeatureModuleEntity(dependsOn: [], id: 'pcLink', enabledByDefault: true, title: _title);
const _pcClipboard = FeatureModuleEntity(dependsOn: ['pcLink'], id: 'pcClipboard', enabledByDefault: true, title: _title);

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
    final done = WatchFeatureStatusesUseCase(FeatureRegistry(const [_pcLink, _pcClipboard]), repository).execute(null).forEach(results.add);

    repository.flags
      ..add(const Right({}))
      ..add(Left(failure))
      ..add(const Right({'pcLink': false}));
    await repository.flags.close();
    await done;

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
}

String _title(GDLocalizations strings) => 'Module';
