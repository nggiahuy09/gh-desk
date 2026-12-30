part of 'hotspot_bloc.dart';

@immutable
sealed class HotspotState with Equatable {
  const HotspotState({this.isEnabled});

  // Null before the first read and once several reads in a row have failed.
  final bool? isEnabled;

  @override
  List<Object?> get props => [isEnabled];
}

final class HotspotLoadingState extends HotspotState {
  const HotspotLoadingState();
}

final class HotspotChangedState extends HotspotState {
  const HotspotChangedState({super.isEnabled});
}

// System Settings shows for a moment; isEnabled is still what was last read.
final class HotspotSwitchingState extends HotspotState {
  const HotspotSwitchingState({super.isEnabled});
}

// Navigation: the accessibility service is off, so the view opens the steps to switch it on.
final class HotspotAccessMissingState extends HotspotState {
  const HotspotAccessMissingState({super.isEnabled});
}

// The view shows the message briefly; the next read replaces this state.
final class HotspotSwitchErrorState extends HotspotState {
  const HotspotSwitchErrorState({required this.getMessage, super.isEnabled});

  final String Function(GDLocalizations strings) getMessage;

  @override
  List<Object?> get props => [...super.props, getMessage];
}
