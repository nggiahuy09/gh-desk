part of 'network_bloc.dart';

@immutable
sealed class NetworkEvent {
  const NetworkEvent();
}

final class _NetworkSpeedWatchEvent extends NetworkEvent {
  const _NetworkSpeedWatchEvent();
}

final class _NetworkUsageWatchEvent extends NetworkEvent {
  const _NetworkUsageWatchEvent();
}
