// Estimates when a charging battery is full from the times its level went up, for phones whose system gives no estimate.
// One per watched stream: it keeps the rises it has seen.
final class BatteryChargeEstimator {
  // Only rises this recent count, so the rate follows a charger that changed (fast charge ending, a weaker cable),
  // but the last few always count, so a slow charger still gets an estimate.
  static const _window = Duration(minutes: 20);
  static const _minimumKept = 3;
  // A rate from a single percent is too rough to show.
  static const _minimumRise = 2;

  final _rises = <({DateTime at, int level})>[];
  int? _lastLevel;

  // Call on every read while charging; null at 100% or before the level has gone up _minimumRise percents.
  DateTime? estimateFullAt(DateTime now, int? level) {
    final lastLevel = _lastLevel;
    _lastLevel = level;
    if (level == null || lastLevel == null || level < lastLevel) {
      _rises.clear();
      return null;
    }
    if (level > lastLevel) _rises.add((at: now, level: level));
    while (_rises.length > _minimumKept && now.difference(_rises.first.at) > _window) {
      _rises.removeAt(0);
    }
    if (_rises.isEmpty || level >= 100) return null;

    final first = _rises.first;
    final last = _rises.last;
    final risen = last.level - first.level;
    if (risen < _minimumRise) return null;
    return last.at.add(last.at.difference(first.at) * ((100 - last.level) / risen));
  }

  // Call on every read while not charging: the next charge starts with no rises.
  void reset() {
    _rises.clear();
    _lastLevel = null;
  }
}
