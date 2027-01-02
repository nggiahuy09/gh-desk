import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

// One launcher icon of the phone; an app can have more than one.
@immutable
final class InstalledAppEntity with Equatable {
  const InstalledAppEntity({required this.activityName, required this.label, required this.packageName});

  // With packageName, names the screen the icon opens.
  final String activityName;
  // In the phone language, never empty.
  final String label;
  final String packageName;

  @override
  List<Object?> get props => [activityName, label, packageName];
}
