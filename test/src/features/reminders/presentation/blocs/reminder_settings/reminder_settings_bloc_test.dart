import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/database/gd_database.dart';
import 'package:gh_deck/di/di.dart';
import 'package:gh_deck/src/features/reminders/data/datasources/reminder_foreground_datasrc.dart';
import 'package:gh_deck/src/features/reminders/data/datasources/reminder_local_datasrc.dart';
import 'package:gh_deck/src/features/reminders/data/repositories/reminder_repo_impl.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_active_hours.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_entity.dart';
import 'package:gh_deck/src/features/reminders/domain/entities/reminder_rule.dart';
import 'package:gh_deck/src/features/reminders/domain/repositories/reminder_repo.dart';
import 'package:gh_deck/src/features/reminders/presentation/blocs/reminder_settings/reminder_settings_bloc.dart';
import 'package:logging/logging.dart';

import '../../../../../../helpers/log_capture.dart';

void main() {
  late GDDatabase database;

  setUp(() {
    database = GDDatabase(NativeDatabase.memory());
    getIt
      ..registerSingleton(ReminderLocalDatasource(database))
      ..registerSingleton(const ReminderForegroundDatasource(Stream.empty()))
      ..registerSingleton<ReminderRepository>(ReminderRepositoryImpl());
  });

  tearDown(() async {
    await getIt.reset();
    await database.close();
  });

  test('starts loading, then shows the presets', () async {
    final bloc = ReminderSettingsBloc();
    addTearDown(bloc.close);
    expect(bloc.state, const ReminderSettingsLoadingState());

    await pumpEventQueue();

    expect(bloc.state, isA<ReminderSettingsLoadedState>());
    expect(bloc.state.reminders.map((reminder) => reminder.type), [ReminderType.water, ReminderType.eyeBreak, ReminderType.standUp, ReminderType.bedtime]);
  });

  test('changes sent together are all kept, and touch only their own reminder', () async {
    final bloc = await _loadedBloc();
    final others = bloc.state.reminders.where((reminder) => reminder.type != ReminderType.standUp).toList();
    final id = _of(bloc, ReminderType.standUp).id;

    bloc
      ..add(ReminderSettingsToggleEvent(id, isEnabled: true))
      ..add(ReminderSettingsIntervalEvent(id: id, minutes: 45))
      ..add(ReminderSettingsActiveHoursEvent(id: id, fromMinute: 9 * 60, toMinute: 18 * 60));
    await pumpEventQueue();

    final standUp = _of(bloc, ReminderType.standUp);
    expect(standUp.isEnabled, isTrue);
    expect(standUp.rule, IntervalReminderRule(45));
    expect(standUp.activeHours, ReminderActiveHours(fromMinute: 9 * 60, toMinute: 18 * 60));
    expect(bloc.state.reminders.where((reminder) => reminder.type != ReminderType.standUp), others);
  });

  test('active hours can be lifted, and a daily reminder moved to another time', () async {
    final bloc = await _loadedBloc();

    bloc
      ..add(ReminderSettingsAllDayEvent(_of(bloc, ReminderType.water).id))
      ..add(ReminderSettingsDailyTimeEvent(id: _of(bloc, ReminderType.bedtime).id, minuteOfDay: 22 * 60));
    await pumpEventQueue();

    expect(_of(bloc, ReminderType.water).activeHours, isNull);
    expect(_of(bloc, ReminderType.bedtime).rule, DailyReminderRule(22 * 60));
  });

  test('a change that cannot be saved is reported each time, and what was shown stays', () async {
    final records = captureLogs();
    final bloc = await _loadedBloc();
    final shown = bloc.state;
    await database.customStatement('CREATE TRIGGER no_update BEFORE UPDATE ON reminders BEGIN SELECT RAISE(ABORT, "full"); END');
    final states = expectLater(
      bloc.stream,
      emitsInOrder([isA<ReminderSettingsSaveErrorState>(), shown, isA<ReminderSettingsSaveErrorState>(), shown]),
    );

    final event = ReminderSettingsToggleEvent(shown.reminders.first.id, isEnabled: false);
    bloc
      ..add(event)
      ..add(event);

    await states;
    expect(records.where((record) => record.level == Level.SEVERE), hasLength(2));
  });

  test('a change to a deleted reminder does nothing', () async {
    final bloc = await _loadedBloc();
    final id = bloc.state.reminders.first.id;
    await getIt.get<ReminderRepository>().delete(id);
    await pumpEventQueue();

    bloc.add(ReminderSettingsToggleEvent(id, isEnabled: false));
    await pumpEventQueue();

    expect(bloc.state, isA<ReminderSettingsLoadedState>());
    expect(bloc.state.reminders, hasLength(3));
  });

  test('reminders that cannot be read say so', () async {
    await database.customStatement('ALTER TABLE reminders RENAME TO reminders_away');

    expect((await _loadedBloc()).state, const ReminderSettingsLoadErrorState(reminders: []));
  });
}

ReminderEntity _of(ReminderSettingsBloc bloc, ReminderType type) => bloc.state.reminders.firstWhere((reminder) => reminder.type == type);

Future<ReminderSettingsBloc> _loadedBloc() async {
  final bloc = ReminderSettingsBloc();
  addTearDown(bloc.close);
  await pumpEventQueue();
  return bloc;
}
