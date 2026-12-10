part of 'permission_guide_bloc.dart';

// Every state carries the last status read; it is null until the first read succeeds.
@immutable
sealed class PermissionGuideState with Equatable {
  const PermissionGuideState({this.status});

  final PermissionStatus? status;

  @override
  List<Object?> get props => [status];
}

final class PermissionGuideLoadingState extends PermissionGuideState {
  const PermissionGuideLoadingState();
}

final class PermissionGuideLoadErrorState extends PermissionGuideState {
  const PermissionGuideLoadErrorState();
}

// Not granted: denied, blocked or unavailable.
final class PermissionGuideLoadedState extends PermissionGuideState {
  const PermissionGuideLoadedState({required PermissionStatus super.status});
}

// Navigation: the view closes the guide and reports the grant.
final class PermissionGuideGrantedState extends PermissionGuideState {
  const PermissionGuideGrantedState() : super(status: PermissionStatus.granted);
}

// The status stays as it was; the view shows a brief error.
final class PermissionGuideActionErrorState extends PermissionGuideState {
  const PermissionGuideActionErrorState({super.status});
}
