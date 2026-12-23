part of 'water_bloc.dart';

@immutable
sealed class WaterState with Equatable {
  const WaterState({this.intake});

  // Null before the first read and while reading fails.
  final WaterIntakeEntity? intake;

  @override
  List<Object?> get props => [intake];
}

final class WaterLoadingState extends WaterState {
  const WaterLoadingState();
}

final class WaterLoadedState extends WaterState {
  const WaterLoadedState({required WaterIntakeEntity super.intake});
}

final class WaterLoadErrorState extends WaterState {
  const WaterLoadErrorState();
}

// A glass was not logged or taken back, or the preferences were not saved. Only for a listener to show an error: the state before it follows at once.
final class WaterSaveErrorState extends WaterState {
  const WaterSaveErrorState({super.intake});
}
