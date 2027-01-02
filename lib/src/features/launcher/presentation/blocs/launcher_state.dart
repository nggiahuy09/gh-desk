part of 'launcher_bloc.dart';

@immutable
sealed class LauncherState with Equatable {
  const LauncherState({this.isDefault});

  // Null before the first check and after one that failed.
  final bool? isDefault;

  @override
  List<Object?> get props => [isDefault];
}

final class LauncherLoadingState extends LauncherState {
  const LauncherLoadingState();
}

final class LauncherCheckedState extends LauncherState {
  const LauncherCheckedState({super.isDefault});
}

// For a listener only: the view shows a message, and a checked state follows at once.
final class LauncherSettingsErrorState extends LauncherState {
  const LauncherSettingsErrorState({super.isDefault});
}
