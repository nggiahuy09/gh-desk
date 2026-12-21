import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

@immutable
final class KeepAliveStatus with Equatable {
  KeepAliveStatus({
    required Iterable<KeepAliveStep> confirmedSteps,
    required this.isBatteryExempt,
    required this.isColorOs,
    required this.isIntroDismissed,
  }) : confirmedSteps = Set.unmodifiable(confirmedSteps);

  final Set<KeepAliveStep> confirmedSteps;
  final bool isBatteryExempt;
  final bool isColorOs;
  final bool isIntroDismissed;

  bool get isComplete => isBatteryExempt && (!isColorOs || confirmedSteps.length == KeepAliveStep.values.length);

  @override
  List<Object?> get props => [confirmedSteps, isBatteryExempt, isColorOs, isIntroDismissed];
}

enum KeepAliveStep { autoStart, backgroundActivity, recentsLock }
