part of 'shell_bloc.dart';

@immutable
sealed class ShellEvent {
  const ShellEvent();
}

final class _ShellWatchEvent extends ShellEvent {
  const _ShellWatchEvent();
}
