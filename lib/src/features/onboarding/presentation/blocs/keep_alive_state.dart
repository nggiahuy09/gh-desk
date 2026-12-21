part of 'keep_alive_bloc.dart';

@immutable
sealed class KeepAliveState with Equatable {
  const KeepAliveState(this.status, {required this.showAutoStartFallback});

  final KeepAliveStatus? status;
  final bool showAutoStartFallback;

  @override
  List<Object?> get props => [status, showAutoStartFallback];
}

final class KeepAliveReadyState extends KeepAliveState {
  const KeepAliveReadyState(super.status, {required super.showAutoStartFallback});
}

final class KeepAliveBusyState extends KeepAliveState {
  const KeepAliveBusyState(super.status, {required super.showAutoStartFallback});
}

final class KeepAliveErrorState extends KeepAliveState {
  const KeepAliveErrorState(super.status, {required super.showAutoStartFallback});
}

final class KeepAliveExitState extends KeepAliveState {
  const KeepAliveExitState(super.status, {required super.showAutoStartFallback});
}
