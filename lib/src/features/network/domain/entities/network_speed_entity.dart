import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

// Average over the last few seconds, Wi-Fi and mobile together.
@immutable
final class NetworkSpeedEntity with Equatable {
  const NetworkSpeedEntity({required this.downBitsPerSecond, required this.upBitsPerSecond});

  final int downBitsPerSecond;
  final int upBitsPerSecond;

  @override
  List<Object?> get props => [downBitsPerSecond, upBitsPerSecond];
}
