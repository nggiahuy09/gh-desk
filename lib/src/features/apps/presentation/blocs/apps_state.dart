part of 'apps_bloc.dart';

@immutable
sealed class AppsState with Equatable {
  AppsState({List<InstalledAppEntity> apps = const [], Map<InstalledAppEntity, Uint8List> icons = const {}}) : apps = List.unmodifiable(apps), icons = Map.unmodifiable(icons);

  final List<InstalledAppEntity> apps;
  // PNGs; an app without an entry has no icon yet.
  final Map<InstalledAppEntity, Uint8List> icons;

  @override
  List<Object?> get props => [apps, icons];
}

final class AppsLoadingState extends AppsState {}

final class AppsLoadedState extends AppsState {
  AppsLoadedState({required super.apps, super.icons});
}

final class AppsLoadErrorState extends AppsState {}

// For a listener only: the view shows a message, and a loaded state follows at once.
final class AppsOpenErrorState extends AppsState {
  AppsOpenErrorState({required super.apps, required super.icons, required this.appLabel});

  final String appLabel;

  @override
  List<Object?> get props => [...super.props, appLabel];
}
