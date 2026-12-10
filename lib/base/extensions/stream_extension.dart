import 'dart:async';

extension GDStreamExtension<A> on Stream<A> {
  // Emits once both streams have emitted, then on every event of either, with the latest of each.
  // Errors pass through; it ends when both streams have ended.
  Stream<R> combineLatestWith<B, R>(Stream<B> other, R Function(A first, B second) combine) => _CombineLatest<A, B, R>(this, other, combine).stream;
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
