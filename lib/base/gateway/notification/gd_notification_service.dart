import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logging/logging.dart';

import '../../../l10n/gd_strings.dart';

// Posts local notifications on Android; on other platforms (no Android plugin) it posts nothing and reports them off.
// The plugin is set up and the channels created on first use, not at startup.
final class GDNotificationService {
  GDNotificationService(this._plugin);

  factory GDNotificationService.create() =>
      GDNotificationService(FlutterLocalNotificationsPlugin().resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>());

  final AndroidFlutterLocalNotificationsPlugin? _plugin;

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

  // Shows the system pop-up when Android still allows it; returns whether notifications are on afterwards.
  Future<bool> requestPermission() async {
    final plugin = _plugin;
    if (plugin == null) return false;
    await _ensureSetUp(plugin);
    return await plugin.requestNotificationsPermission() ?? false;
  }

  // The same id replaces a notification still showing instead of adding a second one.
  Future<void> show({required GDNotificationChannel channel, required String body, required String title, required int id}) async {
    final plugin = _plugin;
    if (plugin == null) return;
    final strings = await _ensureSetUp(plugin);
    await plugin.show(
      id: id,
      title: title,
      body: body,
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
    final strings = lookupGDLocalizations(basicLocaleListResolution(WidgetsBinding.instance.platformDispatcher.locales, GDLocalizations.supportedLocales));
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
  alerts('alerts', Importance.high, _alertsName, _alertsDescription);

  const GDNotificationChannel(this.id, this.importance, this.name, this.description);

  final String id;
  final Importance importance;
  final String Function(GDLocalizations strings) name;
  final String Function(GDLocalizations strings) description;
}

String _alertsName(GDLocalizations strings) => strings.notificationAlertsChannelName;

String _alertsDescription(GDLocalizations strings) => strings.notificationAlertsChannelDescription;
