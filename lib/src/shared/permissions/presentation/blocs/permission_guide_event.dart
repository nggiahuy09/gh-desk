part of 'permission_guide_bloc.dart';

@immutable
sealed class PermissionGuideEvent {
  const PermissionGuideEvent();
}

final class _PermissionGuideWatchEvent extends PermissionGuideEvent {
  const _PermissionGuideWatchEvent();
}

final class PermissionGuideCheckAgainEvent extends PermissionGuideEvent {
  const PermissionGuideCheckAgainEvent();
}

final class PermissionGuideOpenSettingsEvent extends PermissionGuideEvent {
  const PermissionGuideOpenSettingsEvent();
}

final class PermissionGuideRequestEvent extends PermissionGuideEvent {
  const PermissionGuideRequestEvent();
}
