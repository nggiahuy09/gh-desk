import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

// Handles an event only once no newer one has come for the given time. A newer event also cancels a handler still running,
// so a slow answer to an old query never lands after the newer one. An event still waiting when the bloc closes is dropped.
EventTransformer<E> debounceRestartable<E>(Duration duration) =>
    (events, mapper) => _DebounceRestartable<E>(events, mapper, duration).stream;

// Handles one event at a time, in the order they came: the next starts once the one before has finished.
EventTransformer<E> sequential<E>() =>
    (events, mapper) => events.asyncExpand(mapper);

final class _DebounceRestartable<E> {
  _DebounceRestartable(this._events, this._mapper, this._duration) {
    _controller = StreamController<E>(onListen: _onListen, onCancel: _onCancel);
  }

  final Duration _duration;
  final Stream<E> _events;
  final EventMapper<E> _mapper;

  late final StreamController<E> _controller;
  StreamSubscription<E>? _eventsSubscription;
  StreamSubscription<E>? _handlerSubscription;
  Timer? _timer;
  bool _isEventsDone = false;

  Stream<E> get stream => _controller.stream;

  void _onListen() => _eventsSubscription = _events.listen(_onEvent, onError: _controller.addError, onDone: _onEventsDone);

  void _onEvent(E event) {
    _timer?.cancel();
    unawaited(_handlerSubscription?.cancel());
    _handlerSubscription = null;
    _timer = Timer(_duration, () => _handle(event));
  }

  void _handle(E event) {
    _timer = null;
    _handlerSubscription = _mapper.call(event).listen(_controller.add, onError: _controller.addError, onDone: _onHandlerDone);
  }

  void _onHandlerDone() {
    _handlerSubscription = null;
    _closeIfDone();
  }

  void _onEventsDone() {
    _isEventsDone = true;
    _timer?.cancel();
    _timer = null;
    _closeIfDone();
  }

  void _closeIfDone() {
    if (_isEventsDone && _timer == null && _handlerSubscription == null) unawaited(_controller.close());
  }

  Future<void> _onCancel() async {
    _timer?.cancel();
    await _eventsSubscription?.cancel();
    await _handlerSubscription?.cancel();
  }
}
