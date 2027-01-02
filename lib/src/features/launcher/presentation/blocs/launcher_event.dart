part of 'launcher_bloc.dart';

@immutable
sealed class LauncherEvent {
  const LauncherEvent();
}

final class LauncherCheckEvent extends LauncherEvent {
  const LauncherCheckEvent();
}

final class LauncherSettingsOpenEvent extends LauncherEvent {
  const LauncherSettingsOpenEvent();
}
