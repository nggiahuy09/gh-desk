import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:logging/logging.dart';

import '../../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../../base/extensions/bloc_extension.dart';
import '../../../../../../base/extensions/stream_extension.dart';
import '../../../../../../di/di.dart';
import '../../../../../shared/feature_registry/domain/entities/feature_registry.dart';
import '../../../../../shared/feature_registry/domain/entities/feature_status_entity.dart';
import '../../../../../shared/feature_registry/domain/repositories/feature_registry_repo.dart';
import '../../../../../shared/feature_registry/domain/usecases/watch_feature_statuses_uc.dart';
import '../../../../../shared/helpers/bloc/gd_event_transformers.dart';
import '../../../../../shared/permissions/domain/repositories/permission_repo.dart';
import '../../../domain/entities/battery_alert_enum.dart';
import '../../../domain/entities/battery_alert_preferences_entity.dart';
import '../../../domain/entities/battery_alerts_module.dart';
import '../../../domain/entities/battery_entity.dart';
import '../../../domain/repositories/battery_alert_repo.dart';
import '../../../domain/repositories/battery_repo.dart';
import '../../../domain/rules/battery_alert_tracker.dart';
import '../../../domain/usecases/read_raised_battery_alerts_uc.dart';
import '../../../domain/usecases/save_raised_battery_alerts_uc.dart';
import '../../../domain/usecases/show_battery_alert_uc.dart';
import '../../../domain/usecases/watch_battery_alert_preferences_uc.dart';
import '../../../domain/usecases/watch_battery_uc.dart';

part 'battery_alert_event.dart';
part 'battery_alert_state.dart';

// Posts battery alerts while the Battery alerts module is active, from the battery readings and Settings › Battery;
// BatteryAlertTracker decides what is new. It has no screen: HomePage provides it so it lives as long as Home.
final class BatteryAlertBloc extends Bloc<BatteryAlertEvent, BatteryAlertState> {
  BatteryAlertBloc() : super(const BatteryAlertIdleState()) {
    on<_BatteryAlertWatchModuleEvent>(_watchModuleEventHandler);
    // A newer event cancels the watch still running, so switching the module off stops the alerts at once.
    on<_BatteryAlertModuleChangedEvent>(_moduleChangedEventHandler, transformer: debounceRestartable(Duration.zero));

    add(const _BatteryAlertWatchModuleEvent());
  }

  final _readRaisedAlerts = ReadRaisedBatteryAlertsUseCase(getIt.get<BatteryAlertRepository>());
  final _saveRaisedAlerts = SaveRaisedBatteryAlertsUseCase(getIt.get<BatteryAlertRepository>());
  final _showAlert = ShowBatteryAlertUseCase(getIt.get<BatteryAlertRepository>());
  final _watchBattery = WatchBatteryUseCase(getIt.get<BatteryRepository>());
  final _watchPreferences = WatchBatteryAlertPreferencesUseCase(getIt.get<BatteryAlertRepository>());
  final _watchStatuses = WatchFeatureStatusesUseCase(getIt.get<FeatureRegistry>(), getIt.get<FeatureRegistryRepository>(), getIt.get<PermissionRepository>());

  // Null when the statuses cannot be read, so a passing failure keeps the alerts as they are.
  static bool? _isActiveIn(Either<GDException, List<FeatureStatusEntity>> statuses) => statuses.fold(
    (failure) {
      _log.warning('Module statuses failed to load; battery alerts stay as they are', failure.error, failure.stackTrace);
      return null;
    },
    (statuses) => statuses.any((status) => status.module.id == batteryAlertsModule.id && status.isActive),
  );

  static final _log = Logger('BatteryAlerts');

  // Only a change between active and not restarts the watch, so another module's switch never resets the tracker.
  Future<void> _watchModuleEventHandler(_BatteryAlertWatchModuleEvent event, Emitter<BatteryAlertState> emit) => emit.onEach(
    _watchStatuses.execute(null).map(_isActiveIn).where((isActive) => isActive != null).distinct(),
    onData: (isActive) => maybeAdd(_BatteryAlertModuleChangedEvent(isActive: isActive ?? false)),
  );

  // The tracker starts from the alerts raised when the app last ran, so a restart while a condition holds does not alert
  // again. Switching the module off (or losing the permission) forgets them, so switching it on while hot alerts once.
  Future<void> _moduleChangedEventHandler(_BatteryAlertModuleChangedEvent event, Emitter<BatteryAlertState> emit) async {
    if (!event.isActive) {
      emit(const BatteryAlertIdleState());
      return _saveRaised(const {});
    }

    emit(const BatteryAlertWatchingState());
    final raised = await _readRaisedAlerts.execute(null);
    if (emit.isDone) return;
    final tracker = BatteryAlertTracker(
      raised.getOrElse((failure) {
        _log.warning('Raised battery alerts failed to load; starting with none', failure.error, failure.stackTrace);
        return const {};
      }),
    );
    await emit.onEach(
      _watchBattery
          .execute(null)
          .combineLatestWith(_watchPreferences.execute(null), (battery, preferences) => (battery, preferences))
          .unpaused
          .asyncMap(
            (values) => _raiseAlerts(tracker, values.$1, values.$2),
          ),
      onData: (_) {},
    );
  }

  // A failed battery read raises nothing (BatteryBloc shows and logs it); unreadable preferences fall back to the defaults.
  Future<void> _raiseAlerts(
    BatteryAlertTracker tracker,
    Either<GDException, BatteryEntity> battery,
    Either<GDException, BatteryAlertPreferencesEntity> preferences,
  ) async {
    final reading = battery.toNullable();
    if (reading == null) return;
    final choices = preferences.getOrElse((failure) {
      _log.warning('Battery alert settings failed to load; using the defaults', failure.error, failure.stackTrace);
      return const BatteryAlertPreferencesEntity();
    });
    final raisedBefore = tracker.raised;
    final alerts = tracker.check(reading, choices);
    if (!setEquals(raisedBefore, tracker.raised)) await _saveRaised(tracker.raised);
    for (final alert in alerts) {
      final result = await _showAlert.execute(ShowBatteryAlertInput(reading, alert));
      result.fold(
        (failure) => _log.severe('Posting the ${alert.name} battery alert failed', failure.error, failure.stackTrace),
        (_) => _log.info('Posted the ${alert.name} battery alert'),
      );
    }
  }

  Future<void> _saveRaised(Set<BatteryAlert> alerts) async {
    final result = await _saveRaisedAlerts.execute(alerts);
    result.fold((failure) => _log.warning('Saving the raised battery alerts failed', failure.error, failure.stackTrace), (_) {});
  }
}
