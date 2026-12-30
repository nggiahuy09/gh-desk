import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/hotspot/domain/repositories/hotspot_repo.dart';

// Sends its first read on listen and then only what the test sends; a switch waits for finishSwitch().
final class FakeHotspotRepository extends HotspotRepository {
  FakeHotspotRepository({Either<GDException, bool> firstRead = const Right(false)}) : _firstRead = firstRead;

  final Either<GDException, bool> _firstRead;
  final _reads = StreamController<Either<GDException, bool>>.broadcast();
  final List<bool> _switches = [];

  Completer<Either<GDException, void>>? _pendingSwitch;

  bool get isWatched => _reads.hasListener;

  List<bool> get switches => List.unmodifiable(_switches);

  void finishSwitch([Either<GDException, void> result = const Right(null)]) => _pendingSwitch?.complete(result);

  void sendRead(Either<GDException, bool> read) => _reads.add(read);

  @override
  Future<Either<GDException, void>> setEnabled({required bool isEnabled}) {
    _switches.add(isEnabled);
    final pendingSwitch = Completer<Either<GDException, void>>();
    _pendingSwitch = pendingSwitch;
    return pendingSwitch.future;
  }

  @override
  Stream<Either<GDException, bool>> watchEnabled() async* {
    yield _firstRead;
    yield* _reads.stream;
  }
}

// What GDInjection provides to the HotspotBloc; reset after the test.
void registerHotspotRepository([FakeHotspotRepository? repository]) {
  getIt.registerSingleton<HotspotRepository>(repository ?? FakeHotspotRepository());
  addTearDown(getIt.reset);
}
