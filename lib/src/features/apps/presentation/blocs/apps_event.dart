part of 'apps_bloc.dart';

@immutable
sealed class AppsEvent {
  const AppsEvent();
}

final class AppsRefreshEvent extends AppsEvent {
  const AppsRefreshEvent();
}

// Ignored for an icon already loaded or on its way.
final class AppsIconLoadEvent extends AppsEvent {
  const AppsIconLoadEvent(this.app, this.sizePx);

  final InstalledAppEntity app;
  final int sizePx;
}

final class AppsOpenEvent extends AppsEvent {
  const AppsOpenEvent(this.app);

  final InstalledAppEntity app;
}
