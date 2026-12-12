import 'package:flutter/widgets.dart';
import 'package:remixicon/remixicon.dart';

import '../../../../../l10n/gd_strings.dart';

// The sky now, grouped from the WMO weather code Open-Meteo sends (intensity is dropped: the panel shows one word).
enum WeatherCondition {
  clear(RemixIcons.sun_line, RemixIcons.moon_line, _clearLabel),
  mainlyClear(RemixIcons.sun_line, RemixIcons.moon_line, _mainlyClearLabel),
  partlyCloudy(RemixIcons.sun_cloudy_line, RemixIcons.moon_cloudy_line, _partlyCloudyLabel),
  overcast(RemixIcons.cloudy_line, RemixIcons.cloudy_line, _overcastLabel),
  fog(RemixIcons.mist_line, RemixIcons.mist_line, _fogLabel),
  drizzle(RemixIcons.drizzle_line, RemixIcons.drizzle_line, _drizzleLabel),
  rain(RemixIcons.rainy_line, RemixIcons.rainy_line, _rainLabel),
  freezingRain(RemixIcons.hail_line, RemixIcons.hail_line, _freezingRainLabel),
  rainShowers(RemixIcons.showers_line, RemixIcons.showers_line, _rainShowersLabel),
  snow(RemixIcons.snowy_line, RemixIcons.snowy_line, _snowLabel),
  snowShowers(RemixIcons.snowy_line, RemixIcons.snowy_line, _snowShowersLabel),
  thunderstorm(RemixIcons.thunderstorms_line, RemixIcons.thunderstorms_line, _thunderstormLabel),
  unknown(RemixIcons.cloud_line, RemixIcons.cloud_line, _unknownLabel);

  const WeatherCondition(this.dayIcon, this.nightIcon, this.label);

  final IconData dayIcon;
  final IconData nightIcon;
  final String Function(GDLocalizations strings) label;

  // A code outside Open-Meteo's WMO table reads as unknown, so a new code never fails the panel.
  static WeatherCondition fromRemote(int code) => switch (code) {
    0 => clear,
    1 => mainlyClear,
    2 => partlyCloudy,
    3 => overcast,
    45 || 48 => fog,
    51 || 53 || 55 => drizzle,
    61 || 63 || 65 => rain,
    56 || 57 || 66 || 67 => freezingRain,
    80 || 81 || 82 => rainShowers,
    71 || 73 || 75 || 77 => snow,
    85 || 86 => snowShowers,
    95 || 96 || 99 => thunderstorm,
    _ => unknown,
  };

  IconData iconOf({required bool isDay}) => isDay ? dayIcon : nightIcon;
}

String _clearLabel(GDLocalizations strings) => strings.weatherConditionClear;

String _mainlyClearLabel(GDLocalizations strings) => strings.weatherConditionMainlyClear;

String _partlyCloudyLabel(GDLocalizations strings) => strings.weatherConditionPartlyCloudy;

String _overcastLabel(GDLocalizations strings) => strings.weatherConditionOvercast;

String _fogLabel(GDLocalizations strings) => strings.weatherConditionFog;

String _drizzleLabel(GDLocalizations strings) => strings.weatherConditionDrizzle;

String _rainLabel(GDLocalizations strings) => strings.weatherConditionRain;

String _freezingRainLabel(GDLocalizations strings) => strings.weatherConditionFreezingRain;

String _rainShowersLabel(GDLocalizations strings) => strings.weatherConditionRainShowers;

String _snowLabel(GDLocalizations strings) => strings.weatherConditionSnow;

String _snowShowersLabel(GDLocalizations strings) => strings.weatherConditionSnowShowers;

String _thunderstormLabel(GDLocalizations strings) => strings.weatherConditionThunderstorm;

String _unknownLabel(GDLocalizations strings) => strings.weatherConditionUnknown;
