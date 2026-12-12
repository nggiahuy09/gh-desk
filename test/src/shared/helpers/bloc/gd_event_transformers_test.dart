import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/src/shared/helpers/bloc/gd_event_transformers.dart';

const _pause = Duration(milliseconds: 300);
const _work = Duration(milliseconds: 100);

// Adds each query it handles to its state, after a moment of work.
final class _EchoBloc extends Bloc<String, List<String>> {
  _EchoBloc() : super(const []) {
    on<String>(_handle, transformer: debounceRestartable(_pause));
  }

  Future<void> _handle(String event, Emitter<List<String>> emit) async {
    await Future<void>.delayed(_work);
    emit([...state, event]);
  }
}

void main() {
  test('events closer together than the pause are handled once, with the last one', () {
    fakeAsync((async) {
      final bloc = _EchoBloc()
        ..add('D')
        ..add('Da')
        ..add('Da N');
      async.elapse(const Duration(milliseconds: 200));
      bloc.add('Da Na');

      async.elapse(_pause + _work);

      expect(bloc.state, ['Da Na']);
      unawaited(bloc.close());
      async.flushMicrotasks();
    });
  });

  test('events further apart than the pause are each handled', () {
    fakeAsync((async) {
      final bloc = _EchoBloc()..add('Ha');
      async.elapse(_pause + _work);
      bloc.add('Ha Noi');
      async.elapse(_pause + _work);

      expect(bloc.state, ['Ha', 'Ha Noi']);
      unawaited(bloc.close());
      async.flushMicrotasks();
    });
  });

  test('a newer event cancels a handler still running, so the older answer never lands', () {
    fakeAsync((async) {
      final bloc = _EchoBloc()..add('Da');
      async.elapse(_pause + const Duration(milliseconds: 50));
      bloc.add('Da N');
      async.elapse(_pause + _work);

      expect(bloc.state, ['Da N']);
      unawaited(bloc.close());
      async.flushMicrotasks();
    });
  });

  test('an event still waiting when the bloc closes is dropped', () {
    fakeAsync((async) {
      final bloc = _EchoBloc()..add('Da');
      async.elapse(const Duration(milliseconds: 100));
      unawaited(bloc.close());
      async.elapse(_pause + _work);

      expect(bloc.state, isEmpty);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('sequential handles each event, one after another in order', () {
    fakeAsync((async) {
      final bloc = _SlowBloc()
        ..add('°F')
        ..add('1h');
      async.elapse(_work);
      expect(bloc.state, ['°F'], reason: 'the second waits for the first');

      async.elapse(_work);
      expect(bloc.state, ['°F', '1h']);
      unawaited(bloc.close());
      async.flushMicrotasks();
    });
  });
}

// Adds each event to its state after a moment of work, one event at a time.
final class _SlowBloc extends Bloc<String, List<String>> {
  _SlowBloc() : super(const []) {
    on<String>(_handle, transformer: sequential());
  }

  Future<void> _handle(String event, Emitter<List<String>> emit) async {
    await Future<void>.delayed(_work);
    emit([...state, event]);
  }
}
