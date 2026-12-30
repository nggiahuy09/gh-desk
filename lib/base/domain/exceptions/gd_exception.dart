import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../l10n/gd_strings.dart';

// A failure returned as Left; add a subtype for each failure the UI tells apart.
@immutable
sealed class GDException with Equatable implements Exception {
  const GDException([this.error, this.stackTrace]);

  final Object? error;
  final StackTrace? stackTrace;

  String getMessage(GDLocalizations strings);

  // The stack trace is only for logging, so two failures with the same error are equal.
  @override
  List<Object?> get props => [error];
}

final class GDUnknownException extends GDException {
  const GDUnknownException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appUnknownError;
}

// No connection, a timeout or a dropped connection: the same call can work once the phone is back online.
final class GDNetworkException extends GDException {
  const GDNetworkException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appNetworkError;
}

// The server answered with an error status or a body the app cannot read.
final class GDServerException extends GDException {
  const GDServerException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appServerError;
}

// The device location is needed but the location permission is not granted.
final class GDLocationPermissionException extends GDException {
  const GDLocationPermissionException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appLocationPermissionError;
}

// The device location is needed but location is switched off in the phone settings.
final class GDLocationServiceException extends GDException {
  const GDLocationServiceException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appLocationServiceError;
}

// No location fix in time and no earlier one to fall back on.
final class GDLocationUnavailableException extends GDException {
  const GDLocationUnavailableException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appLocationUnavailableError;
}

// The mobile data Android has counted is needed but usage access is not granted.
final class GDUsageAccessException extends GDException {
  const GDUsageAccessException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appUsageAccessError;
}

// Switching the hotspot needs the app's accessibility service, which the user has not switched on or Android has switched off.
final class GDHotspotAccessException extends GDException {
  const GDHotspotAccessException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appHotspotAccessError;
}

// The hotspot did not change, or Android did not say whether it is on; trying again can work.
final class GDHotspotNotChangedException extends GDException {
  const GDHotspotNotChangedException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appHotspotNotChangedError;
}

// System Settings, where the hotspot is switched, cannot open over the phone's lock screen.
final class GDHotspotPhoneLockedException extends GDException {
  const GDHotspotPhoneLockedException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appHotspotPhoneLockedError;
}

// System Settings has disabled the hotspot switch, as Android 16 and older do with Data Saver on.
final class GDHotspotSwitchLockedException extends GDException {
  const GDHotspotSwitchLockedException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appHotspotSwitchLockedError;
}

// The phone has no hotspot page the app can use.
final class GDHotspotUnavailableException extends GDException {
  const GDHotspotUnavailableException(Object super.error, StackTrace super.stackTrace);

  @override
  String getMessage(GDLocalizations strings) => strings.appHotspotUnavailableError;
}
