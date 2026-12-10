import 'package:flutter/material.dart';

import '../../../../base/define/theme/gd_colors.dart';
import '../../../../l10n/gd_strings.dart';

// Fixed values the Home panels show until each feature feeds them its real data.
@immutable
final class HomePreviewData {
  const HomePreviewData({
    required this.aqiLevel,
    required this.batteryFullAt,
    required this.now,
    required this.claudeResetsIn,
    required this.computerSeenAgo,
    required this.computerUptime,
    required this.waterNextIn,
    required this.carrier,
    required this.city,
    required this.computerName,
    required this.networkType,
    required this.computerRamTotalGb,
    required this.computerRamUsedGb,
    required this.networkDownMbps,
    required this.networkMonthGb,
    required this.networkTodayGb,
    required this.waterGoalLiters,
    required this.waterLiters,
    required this.aqi,
    required this.batteryPercent,
    required this.batteryTemperature,
    required this.claudePercent,
    required this.computerCpuPercent,
    required this.temperature,
    required this.unreadCount,
    required this.waterGlassGoal,
    required this.waterGlasses,
    required this.isCharging,
    required this.isComputerLinked,
    required this.weatherCondition,
  });

  // The values drawn on the design canvas: Tuesday 8 December, 09:41.
  static final sample = HomePreviewData(
    aqiLevel: HomeStatusLevel.warn,
    batteryFullAt: DateTime(2026, 12, 8, 11, 5),
    now: DateTime(2026, 12, 8, 9, 41),
    claudeResetsIn: const Duration(hours: 1, minutes: 52),
    computerSeenAgo: const Duration(seconds: 2),
    computerUptime: const Duration(days: 3, hours: 4),
    waterNextIn: const Duration(minutes: 24),
    carrier: 'Viettel 5G',
    city: 'Hà Nội',
    computerName: 'Mac mini',
    networkType: '5G',
    computerRamTotalGb: 16.0,
    computerRamUsedGb: 11.2,
    networkDownMbps: 48.2,
    networkMonthGb: 38.0,
    networkTodayGb: 1.4,
    waterGoalLiters: 2.0,
    waterLiters: 1.25,
    aqi: 86,
    batteryPercent: 62,
    batteryTemperature: 31,
    claudePercent: 68,
    computerCpuPercent: 23,
    temperature: 27,
    unreadCount: 3,
    waterGlassGoal: 8,
    waterGlasses: 5,
    isCharging: true,
    isComputerLinked: true,
    weatherCondition: _partlyCloudy,
  );

  final HomeStatusLevel aqiLevel;
  final DateTime batteryFullAt;
  final DateTime now;
  final Duration claudeResetsIn;
  // Since the last data from the computer arrived.
  final Duration computerSeenAgo;
  final Duration computerUptime;
  // Until the next drink reminder.
  final Duration waterNextIn;
  // Mobile network name as the phone shows it.
  final String carrier;
  final String city;
  final String computerName;
  final String networkType;
  final double computerRamTotalGb;
  final double computerRamUsedGb;
  final double networkDownMbps;
  final double networkMonthGb;
  final double networkTodayGb;
  final double waterGoalLiters;
  final double waterLiters;
  final int aqi;
  final int batteryPercent;
  // Degrees Celsius.
  final int batteryTemperature;
  // Share of the Claude 5-hour window used, 0–100.
  final int claudePercent;
  final int computerCpuPercent;
  // Outdoor, whole degrees Celsius.
  final int temperature;
  // Unread phone notifications.
  final int unreadCount;
  final int waterGlassGoal;
  final int waterGlasses;
  final bool isCharging;
  final bool isComputerLinked;
  final String Function(GDLocalizations strings) weatherCondition;

  static String _partlyCloudy(GDLocalizations strings) => strings.weatherConditionPartlyCloudy;
}

// How good a reading is; picks its status colour.
enum HomeStatusLevel {
  ok,
  warn,
  error;

  Color colorIn(GDColors colors) => switch (this) {
    HomeStatusLevel.ok => colors.ok,
    HomeStatusLevel.warn => colors.warn,
    HomeStatusLevel.error => colors.error,
  };
}
