import 'dart:async';

extension GDStreamExtension<A> on Stream<A> {
  // Emits once both streams have emitted, then on every event of either, with the latest of each.
  // Errors pass through; it ends when both streams have ended.
  Stream<R> combineLatestWith<B, R>(Stream<B> other, R Function(A first, B second) combine) => _CombineLatest<A, B, R>(this, other, combine).stream;

  // Follows only the stream made from the latest event; a new event cancels the one before.
  // Errors pass through; it ends when this stream and the latest inner one have ended.
  Stream<R> switchMap<R>(Stream<R> Function(A event) convert) => _SwitchMap<A, R>(this, convert).stream;

  // Keeps this stream running while its listener is paused; events and errors wait for the listener to resume.
  // For asyncMap, which pauses after every event, on a source that reads again when resumed: a drift query that failed would fail again at once, for ever.
  Stream<A> get unpaused => _Unpaused<A>(this).stream;
}

final class _CombineLatest<A, B, R> {
  _CombineLatest(this._first, this._second, this._combine) {
    _controller = StreamController<R>(onListen: _onListen, onPause: _onPause, onResume: _onResume, onCancel: _onCancel);
  }

  final Stream<A> _first;
  final Stream<B> _second;
  final R Function(A first, B second) _combine;

  late final StreamController<R> _controller;
  StreamSubscription<A>? _firstSubscription;
  StreamSubscription<B>? _secondSubscription;
  late A _latestFirst;
  late B _latestSecond;
  int _doneCount = 0;
  bool _hasFirst = false;
  bool _hasSecond = false;

  Stream<R> get stream => _controller.stream;

  void _onListen() {
    _firstSubscription = _first.listen(_onFirst, onError: _controller.addError, onDone: _onDone);
    _secondSubscription = _second.listen(_onSecond, onError: _controller.addError, onDone: _onDone);
  }

  void _onFirst(A value) {
    _latestFirst = value;
    _hasFirst = true;
    _emit();
  }

  void _onSecond(B value) {
    _latestSecond = value;
    _hasSecond = true;
    _emit();
  }

  void _emit() {
    if (_hasFirst && _hasSecond) _controller.add(_combine.call(_latestFirst, _latestSecond));
  }

  void _onDone() {
    _doneCount++;
    if (_doneCount == 2) unawaited(_controller.close());
  }

  void _onPause() {
    _firstSubscription?.pause();
    _secondSubscription?.pause();
  }

  void _onResume() {
    _firstSubscription?.resume();
    _secondSubscription?.resume();
  }

  Future<void> _onCancel() async {
    await Future.wait([?_firstSubscription?.cancel(), ?_secondSubscription?.cancel()]);
  }
}

final class _SwitchMap<A, R> {
  _SwitchMap(this._source, this._convert) {
    _controller = StreamController<R>(onListen: _onListen, onPause: _onPause, onResume: _onResume, onCancel: _onCancel);
  }

  final Stream<A> _source;
  final Stream<R> Function(A event) _convert;

  late final StreamController<R> _controller;
  StreamSubscription<A>? _sourceSubscription;
  StreamSubscription<R>? _innerSubscription;
  bool _isSourceDone = false;

  Stream<R> get stream => _controller.stream;

  void _onListen() => _sourceSubscription = _source.listen(_onEvent, onError: _controller.addError, onDone: _onSourceDone);

  void _onEvent(A event) {
    unawaited(_innerSubscription?.cancel());
    _innerSubscription = _convert.call(event).listen(_controller.add, onError: _controller.addError, onDone: _onInnerDone);
  }

  void _onSourceDone() {
    _isSourceDone = true;
    _closeIfDone();
  }

  void _onInnerDone() {
    _innerSubscription = null;
    _closeIfDone();
  }

  void _closeIfDone() {
    if (_isSourceDone && _innerSubscription == null) unawaited(_controller.close());
  }

  void _onPause() {
    _sourceSubscription?.pause();
    _innerSubscription?.pause();
  }

  void _onResume() {
    _sourceSubscription?.resume();
    _innerSubscription?.resume();
  }

  Future<void> _onCancel() async {
    await Future.wait([?_sourceSubscription?.cancel(), ?_innerSubscription?.cancel()]);
  }
}

final class _Unpaused<A> {
  _Unpaused(this._source) {
    _controller = StreamController<A>(onListen: _onListen, onCancel: _onCancel);
  }

  final Stream<A> _source;

  late final StreamController<A> _controller;
  StreamSubscription<A>? _subscription;

  Stream<A> get stream => _controller.stream;

  void _onListen() => _subscription = _source.listen(_controller.add, onError: _controller.addError, onDone: _controller.close);

  Future<void> _onCancel() async => _subscription?.cancel();
}
