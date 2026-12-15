import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logging/logging.dart';

import '../../../l10n/gd_strings.dart';

// Posts local notifications on Android; on other platforms (no Android plugin) it posts nothing and reports them off.
// The plugin is set up and the channels created on first use, not at startup.
final class GDNotificationService {
  // locales defaults to the phone's, read through PlatformDispatcher so it also works in an engine with no widgets binding
  // (a foreground service); tests pass their own.
  GDNotificationService(this._plugin, [List<Locale> Function()? locales]) : _locales = locales ?? _phoneLocales;

  factory GDNotificationService.create() =>
      GDNotificationService(FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>());

  final AndroidFlutterLocalNotificationsPlugin? _plugin;
  final List<Locale> Function() _locales;

  static List<Locale> _phoneLocales() => PlatformDispatcher.instance.locales;

  static final _log = Logger('Notifications');
  // A drawable in android/app/src/main/res/drawable; Android tints it white in the status bar.
  static const _icon = 'ic_notification';

  Future<GDLocalizations>? _setUp;

  bool get isSupported => _plugin != null;

  // Android 13+ asks for POST_NOTIFICATIONS; older versions only report whether the user switched notifications off.
  Future<bool> areEnabled() async {
    final plugin = _plugin;
    if (plugin == null) return false;
    await _ensureSetUp(plugin);
    return await plugin.areNotificationsEnabled() ?? false;
  }

  // Shows the system pop-up when Android still allows it; returns whether notifications are on afterwards. The plugin's own
  // answer is only the runtime permission, which stays granted when the user switches the app's notifications off.
  Future<bool> requestPermission() async {
    final plugin = _plugin;
    if (plugin == null) return false;
    await _ensureSetUp(plugin);
    await plugin.requestNotificationsPermission();
    return await plugin.areNotificationsEnabled() ?? false;
  }

  // A kind replaces its own notification still showing instead of adding a second one. The text is built in the phone
  // language, like the channel names, so it reads the same as the rest of the notification shade.
  Future<void> show({required GDNotificationKind kind, required String Function(GDLocalizations strings) body, required String Function(GDLocalizations strings) title}) async {
    final plugin = _plugin;
    if (plugin == null) return;
    final strings = await _ensureSetUp(plugin);
    final channel = kind.channel;
    await plugin.show(
      id: kind.id,
      title: title.call(strings),
      body: body.call(strings),
      notificationDetails: AndroidNotificationDetails(
        channel.id,
        channel.name.call(strings),
        channelDescription: channel.description.call(strings),
        importance: channel.importance,
      ),
    );
  }

  // A failed set-up is tried again on the next call instead of failing every call after it.
  Future<GDLocalizations> _ensureSetUp(AndroidFlutterLocalNotificationsPlugin plugin) async {
    final setUp = _setUp ??= _setUpPlugin(plugin);
    try {
      return await setUp;
    } on Object {
      if (identical(_setUp, setUp)) _setUp = null;
      rethrow;
    }
  }

  // Channel names show in Android's own notification settings, so they follow the phone language.
  Future<GDLocalizations> _setUpPlugin(AndroidFlutterLocalNotificationsPlugin plugin) async {
    await plugin.initialize(settings: const AndroidInitializationSettings(_icon));
    final strings = lookupGDLocalizations(basicLocaleListResolution(_locales.call(), GDLocalizations.supportedLocales));
    for (final channel in GDNotificationChannel.values) {
      await plugin.createNotificationChannel(
        AndroidNotificationChannel(channel.id, channel.name.call(strings), description: channel.description.call(strings), importance: channel.importance),
      );
    }
    _log.info('Notifications set up with ${GDNotificationChannel.values.length} channels');
    return strings;
  }
}

// The channels the app posts to. Android keeps the user's settings per channel id, so an id never changes once released.
enum GDNotificationChannel {
  alerts(id: 'alerts', importance: Importance.high, name: _alertsName, description: _alertsDescription);

  const GDNotificationChannel({required this.id, required this.importance, required this.name, required this.description});

  final String id;
  final Importance importance;
  final String Function(GDLocalizations strings) name;
  final String Function(GDLocalizations strings) description;
}

// Every notification the app posts, each with its own id, so one feature never replaces another's notification.
// A new notification gets a new value here with the next free id.
enum GDNotificationKind {
  batteryHot(1, GDNotificationChannel.alerts),
  batteryFull(2, GDNotificationChannel.alerts);

  const GDNotificationKind(this.id, this.channel);

  final int id;
  final GDNotificationChannel channel;
}

String _alertsName(GDLocalizations strings) => strings.notificationAlertsChannelName;

String _alertsDescription(GDLocalizations strings) => strings.notificationAlertsChannelDescription;
