import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_alert_preferences_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_charge_state_enum.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_entity.dart';
import 'package:gh_deck/src/features/battery/domain/entities/battery_health_enum.dart';
import 'package:gh_deck/src/features/battery/domain/repositories/battery_alert_repo.dart';
import 'package:gh_deck/src/features/battery/domain/repositories/battery_repo.dart';

// The battery drawn on the design canvas: 62%, charging at 31 °C, full at about 11:05.
final BatteryEntity designBattery = BatteryEntity(
  chargeState: BatteryChargeState.charging,
  health: BatteryHealth.good,
  fullAt: DateTime(2026, 12, 8, 11, 5),
  temperatureCelsius: 31.0,
  level: 62,
  isPresent: true,
);

// Sends its first reading on listen and then only what the test sends, so a screen's battery never depends on the phone.
final class FakeBatteryRepository extends BatteryRepository {
  FakeBatteryRepository([Either<GDException, BatteryEntity>? first]) : _first = first ?? Right(designBattery);

  // Sends nothing until the test does, so the row stays loading.
  FakeBatteryRepository.pending() : _first = null;

  final Either<GDException, BatteryEntity>? _first;
  final _readings = StreamController<Either<GDException, BatteryEntity>>.broadcast();

  void send(Either<GDException, BatteryEntity> reading) => _readings.add(reading);

  @override
  Stream<Either<GDException, BatteryEntity>> watchBattery() async* {
    final first = _first;
    if (first != null) yield first;
    yield* _readings.stream;
  }
}

// Settings › Battery in memory: sends the stored preferences and every save, and records the alerts posted.
final class FakeBatteryAlertRepository extends BatteryAlertRepository {
  // Every save answers saveAnswer.
  FakeBatteryAlertRepository({BatteryAlertPreferencesEntity preferences = const BatteryAlertPreferencesEntity(), Either<GDException, void> saveAnswer = const Right(null)})
    : _preferences = preferences,
      _saveAnswer = saveAnswer;

  final _changes = StreamController<Either<GDException, BatteryAlertPreferencesEntity>>.broadcast();
  final _raised = <BatteryAlert>{};
  final _saved = <BatteryAlertPreferencesEntity>[];
  final _shown = <(BatteryAlert, BatteryEntity)>[];

  final Either<GDException, void> _saveAnswer;

  BatteryAlertPreferencesEntity _preferences;

  // What the app would find stored as raised on its next start.
  Set<BatteryAlert> get raised => Set.unmodifiable(_raised);

  List<BatteryAlertPreferencesEntity> get saved => List.unmodifiable(_saved);

  @override
  Future<Either<GDException, Set<BatteryAlert>>> readRaisedAlerts() async => Right(Set.of(_raised));

  List<(BatteryAlert, BatteryEntity)> get shown => List.unmodifiable(_shown);

  @override
  Future<Either<GDException, void>> savePreferences(BatteryAlertPreferencesEntity preferences) async {
    _saved.add(preferences);
    final answer = _saveAnswer;
    if (answer.isRight()) {
      _preferences = preferences;
      _changes.add(Right(preferences));
    }
    return answer;
  }

  @override
  Future<Either<GDException, void>> saveRaisedAlerts(Set<BatteryAlert> alerts) async {
    _raised
      ..clear()
      ..addAll(alerts);
    return const Right(null);
  }

  @override
  Future<Either<GDException, void>> show(BatteryAlert alert, BatteryEntity battery) async {
    _shown.add((alert, battery));
    return const Right(null);
  }

  @override
  Stream<Either<GDException, BatteryAlertPreferencesEntity>> watchPreferences() async* {
    yield Right(_preferences);
    yield* _changes.stream;
  }
}

// What GDInjection provides to the BatteryBloc and BatteryAlertBloc on Home; reset after the test.
void registerBatteryRepository([FakeBatteryRepository? repository, FakeBatteryAlertRepository? alerts]) {
  getIt
    ..registerSingleton<BatteryRepository>(repository ?? FakeBatteryRepository())
    ..registerSingleton<BatteryAlertRepository>(alerts ?? FakeBatteryAlertRepository());
  addTearDown(getIt.reset);
}
