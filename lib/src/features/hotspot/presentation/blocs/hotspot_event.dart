part of 'hotspot_bloc.dart';

@immutable
sealed class HotspotEvent {
  const HotspotEvent();
}

final class _HotspotWatchEvent extends HotspotEvent {
  const _HotspotWatchEvent();
}

// Ignored while an earlier switch still runs.
final class HotspotSwitchEvent extends HotspotEvent {
  const HotspotSwitchEvent({required this.isEnabled});

  final bool isEnabled;
}
