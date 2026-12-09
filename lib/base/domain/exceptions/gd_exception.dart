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
