import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/shared/locale/domain/entities/locale_preference_enum.dart';
import 'package:gh_deck/src/shared/locale/domain/repositories/locale_repo.dart';

// The stored preference kept in memory; a successful write emits it like the real settings table does.
final class FakeLocaleRepository extends LocaleRepository {
  FakeLocaleRepository({LocalePreference stored = LocalePreference.system, GDException? writeFailure}) : _stored = stored, _writeFailure = writeFailure;

  // Every write fails with it when set.
  final GDException? _writeFailure;
  final _writes = <LocalePreference>[];
  final _changes = StreamController<Either<GDException, LocalePreference>>.broadcast();
  LocalePreference _stored;

  List<LocalePreference> get writes => List.unmodifiable(_writes);

  void emitFailure(GDException failure) => _changes.add(Left(failure));

  @override
  Stream<Either<GDException, LocalePreference>> watchPreference() async* {
    yield Right(_stored);
    yield* _changes.stream;
  }

  @override
  Future<Either<GDException, void>> setPreference(LocalePreference preference) async {
    _writes.add(preference);
    final failure = _writeFailure;
    if (failure != null) return Left(failure);
    _stored = preference;
    _changes.add(Right(preference));
    return const Right(null);
  }
}

// What GDInjection provides to AppLocaleBloc; reset after the test.
void registerLocaleRepository(FakeLocaleRepository repository) {
  getIt.registerSingleton<LocaleRepository>(repository);
  addTearDown(getIt.reset);
}
