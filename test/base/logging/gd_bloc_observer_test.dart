import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/logging/gd_bloc_observer.dart';
import 'package:logging/logging.dart';

import '../../helpers/log_capture.dart';

void main() {
  setUp(() {
    final previous = Bloc.observer;
    Bloc.observer = const GDBlocObserver();
    addTearDown(() => Bloc.observer = previous);
  });

  test('an error a Cubit reports is logged with the cubit type', () async {
    final records = captureLogs();
    final cubit = _CounterCubit();
    addTearDown(cubit.close);

    cubit.fail();

    final record = records.single;
    expect(record.level, Level.SEVERE);
    expect(record.loggerName, 'Bloc');
    expect(record.message, '_CounterCubit failed');
    expect(record.error, isA<StateError>());
    expect(record.stackTrace, isNotNull);
  });

  test('an exception thrown in an event handler is logged', () async {
    final records = captureLogs();

    // Bloc rethrows handler exceptions into the zone it was created in.
    final rethrown = <Object>[];
    await runZonedGuarded(() async {
      final bloc = _LoadBloc();
      addTearDown(bloc.close);
      bloc.add(_LoadEvent());
      await pumpEventQueue();
    }, (error, _) => rethrown.add(error));

    expect(records.single.message, '_LoadBloc failed');
    expect(rethrown.single, isA<StateError>());
  });
}

final class _CounterCubit extends Cubit<int> {
  _CounterCubit() : super(0);

  void fail() => addError(StateError('sensor offline'));
}

final class _LoadBloc extends Bloc<_LoadEvent, int> {
  _LoadBloc() : super(0) {
    on<_LoadEvent>((_, _) => throw StateError('db closed'));
  }
}

final class _LoadEvent {}
