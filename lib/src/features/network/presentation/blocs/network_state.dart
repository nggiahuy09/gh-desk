part of 'network_bloc.dart';

@immutable
sealed class NetworkState with Equatable {
  const NetworkState({this.speed, this.usage, this.usageErrorReason});

  // Null before the first measurement and while measuring fails.
  final NetworkSpeedEntity? speed;
  // Null before the first read and while reading fails; usageErrorReason tells which.
  final MobileDataUsageEntity? usage;
  final NetworkUsageErrorReason? usageErrorReason;

  @override
  List<Object?> get props => [speed, usage, usageErrorReason];
}

// Before the first speed or usage has come back.
final class NetworkLoadingState extends NetworkState {
  const NetworkLoadingState();
}

// A new speed or usage; the other one stays as it was.
final class NetworkChangedState extends NetworkState {
  const NetworkChangedState({super.speed, super.usage, super.usageErrorReason});
}

// Why there is no mobile data to show, each with its short caption.
enum NetworkUsageErrorReason {
  accessMissing(_accessMissingCaption),
  unavailable(_unavailableCaption);

  const NetworkUsageErrorReason(this.caption);

  final String Function(GDLocalizations strings) caption;

  static NetworkUsageErrorReason fromFailure(GDException failure) => failure is GDUsageAccessException ? accessMissing : unavailable;
}

String _accessMissingCaption(GDLocalizations strings) => strings.homeNetworkUsageAccessError;

String _unavailableCaption(GDLocalizations strings) => strings.homeNetworkUsageUnavailableError;
