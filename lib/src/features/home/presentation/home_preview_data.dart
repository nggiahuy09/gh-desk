import 'package:flutter/material.dart';

import '../../../../base/define/theme/gd_colors.dart';

// Fixed values the Home panels show until each feature feeds them its real data; the clock and weather are real.
@immutable
final class HomePreviewData {
  const HomePreviewData({
    required this.batteryFullAt,
    required this.claudeResetsIn,
    required this.computerSeenAgo,
    required this.computerUptime,
    required this.waterNextIn,
    required this.carrier,
    required this.computerName,
    required this.networkType,
    required this.computerRamTotalGb,
    required this.computerRamUsedGb,
    required this.networkDownMbps,
    required this.networkMonthGb,
    required this.networkTodayGb,
    required this.waterGoalLiters,
    required this.waterLiters,
    required this.batteryPercent,
    required this.batteryTemperature,
    required this.claudePercent,
    required this.computerCpuPercent,
    required this.unreadCount,
    required this.waterGlassGoal,
    required this.waterGlasses,
    required this.isCharging,
    required this.isComputerLinked,
  });

  // The values drawn on the design canvas.
  static final sample = HomePreviewData(
    batteryFullAt: DateTime(2026, 12, 8, 11, 5),
    claudeResetsIn: const Duration(hours: 1, minutes: 52),
    computerSeenAgo: const Duration(seconds: 2),
    computerUptime: const Duration(days: 3, hours: 4),
    waterNextIn: const Duration(minutes: 24),
    carrier: 'Viettel 5G',
    computerName: 'Mac mini',
    networkType: '5G',
    computerRamTotalGb: 16.0,
    computerRamUsedGb: 11.2,
    networkDownMbps: 48.2,
    networkMonthGb: 38.0,
    networkTodayGb: 1.4,
    waterGoalLiters: 2.0,
    waterLiters: 1.25,
    batteryPercent: 62,
    batteryTemperature: 31,
    claudePercent: 68,
    computerCpuPercent: 23,
    unreadCount: 3,
    waterGlassGoal: 8,
    waterGlasses: 5,
    isCharging: true,
    isComputerLinked: true,
  );

  final DateTime batteryFullAt;
  final Duration claudeResetsIn;
  // Since the last data from the computer arrived.
  final Duration computerSeenAgo;
  final Duration computerUptime;
  // Until the next drink reminder.
  final Duration waterNextIn;
  // Mobile network name as the phone shows it.
  final String carrier;
  final String computerName;
  final String networkType;
  final double computerRamTotalGb;
  final double computerRamUsedGb;
  final double networkDownMbps;
  final double networkMonthGb;
  final double networkTodayGb;
  final double waterGoalLiters;
  final double waterLiters;
  final int batteryPercent;
  // Degrees Celsius.
  final int batteryTemperature;
  // Share of the Claude 5-hour window used, 0–100.
  final int claudePercent;
  final int computerCpuPercent;
  // Unread phone notifications.
  final int unreadCount;
  final int waterGlassGoal;
  final int waterGlasses;
  final bool isCharging;
  final bool isComputerLinked;
}

// How good a reading is; picks its status colour.
enum HomeStatusLevel {
  ok,
  warn,
  error;

  // US AQI bands: good up to 50, moderate up to 100, unhealthy for some people or worse above.
  static HomeStatusLevel fromUsAqi(int usAqi) => switch (usAqi) {
    <= 50 => HomeStatusLevel.ok,
    <= 100 => HomeStatusLevel.warn,
    _ => HomeStatusLevel.error,
  };

  Color colorIn(GDColors colors) => switch (this) {
    HomeStatusLevel.ok => colors.ok,
    HomeStatusLevel.warn => colors.warn,
    HomeStatusLevel.error => colors.error,
  };
}
