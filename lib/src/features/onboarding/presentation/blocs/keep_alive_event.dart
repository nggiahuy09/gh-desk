part of 'keep_alive_bloc.dart';

@immutable
sealed class KeepAliveEvent {
  const KeepAliveEvent();
}

final class KeepAliveRefreshEvent extends KeepAliveEvent {
  const KeepAliveRefreshEvent();
}

final class KeepAliveOpenAutoStartEvent extends KeepAliveEvent {
  const KeepAliveOpenAutoStartEvent();
}

final class KeepAliveOpenBatterySettingsEvent extends KeepAliveEvent {
  const KeepAliveOpenBatterySettingsEvent();
}

final class KeepAliveConfirmStepEvent extends KeepAliveEvent {
  const KeepAliveConfirmStepEvent(this.step, {required this.confirmed});

  final KeepAliveStep step;
  final bool confirmed;
}

final class KeepAliveLeaveEvent extends KeepAliveEvent {
  const KeepAliveLeaveEvent();
}

final class KeepAliveRetryEvent extends KeepAliveEvent {
  const KeepAliveRetryEvent();
}
