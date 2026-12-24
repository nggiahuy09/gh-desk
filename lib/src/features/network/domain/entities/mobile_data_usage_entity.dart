import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

// Mobile data of every SIM, download and upload together.
@immutable
final class MobileDataUsageEntity with Equatable {
  const MobileDataUsageEntity({required this.monthBytes, required this.todayBytes});

  // Since the 1st of the month.
  final int monthBytes;
  final int todayBytes;

  @override
  List<Object?> get props => [monthBytes, todayBytes];
}
