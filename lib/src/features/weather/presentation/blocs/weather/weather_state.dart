part of 'weather_bloc.dart';

@immutable
sealed class WeatherState with Equatable {
  const WeatherState();

  @override
  List<Object?> get props => [];
}

// Before the first refresh has finished.
final class WeatherLoadingState extends WeatherState {
  const WeatherLoadingState();
}

final class WeatherLoadedState extends WeatherState {
  const WeatherLoadedState({required this.location, required this.weather, this.airQuality, this.unit = WeatherTemperatureUnit.celsius});

  // Null when the air quality could not be had; the row then leaves the AQI out.
  final AirQualityEntity? airQuality;
  final LocationEntity location;
  final CurrentWeatherEntity weather;
  final WeatherTemperatureUnit unit;

  @override
  List<Object?> get props => [...super.props, airQuality, location, weather, unit];
}

final class WeatherLoadErrorState extends WeatherState {
  const WeatherLoadErrorState({required this.reason});

  final WeatherErrorReason reason;

  @override
  List<Object?> get props => [...super.props, reason];
}

// Why the row has no weather, each with its short caption.
enum WeatherErrorReason {
  locationPermission(_locationPermissionCaption),
  locationOff(_locationOffCaption),
  locationUnavailable(_locationUnavailableCaption),
  offline(_offlineCaption),
  unavailable(_unavailableCaption);

  const WeatherErrorReason(this.caption);

  final String Function(GDLocalizations strings) caption;

  static WeatherErrorReason fromFailure(GDException failure) => switch (failure) {
    GDLocationPermissionException() => locationPermission,
    GDLocationServiceException() => locationOff,
    GDLocationUnavailableException() => locationUnavailable,
    GDNetworkException() => offline,
    GDServerException() ||
    GDUsageAccessException() ||
    GDHotspotAccessException() ||
    GDHotspotNotChangedException() ||
    GDHotspotPhoneLockedException() ||
    GDHotspotSwitchLockedException() ||
    GDHotspotUnavailableException() ||
    GDUnknownException() => unavailable,
  };

  // Tapping the row then opens the steps to grant the location permission.
  bool get isLocationPermission => this == WeatherErrorReason.locationPermission;
}

String _locationPermissionCaption(GDLocalizations strings) => strings.homeWeatherPermissionError;

String _locationOffCaption(GDLocalizations strings) => strings.homeWeatherLocationOffError;

String _locationUnavailableCaption(GDLocalizations strings) => strings.homeWeatherLocationUnavailableError;

String _offlineCaption(GDLocalizations strings) => strings.homeWeatherOfflineError;

String _unavailableCaption(GDLocalizations strings) => strings.homeWeatherUnavailableError;
