import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Android's notification plugin with no platform channel: records what was set up and shown, and answers with what the test set.
final class FakeNotificationPlugin extends AndroidFlutterLocalNotificationsPlugin {
  // initializeFailure is thrown by the first initialize only, as a plugin failing once would.
  // isPermissionGranted is what a request answers, the runtime permission alone; it defaults to isEnabledAfterRequest.
  FakeNotificationPlugin({Error? initializeFailure, bool? isPermissionGranted, bool isEnabled = false, bool isEnabledAfterRequest = false})
    : _initializeFailure = initializeFailure,
      _isPermissionGranted = isPermissionGranted ?? isEnabledAfterRequest,
      _isEnabled = isEnabled,
      _isEnabledAfterRequest = isEnabledAfterRequest;

  final _calls = <String>[];
  final _channels = <AndroidNotificationChannel>[];
  final _shown = <({AndroidNotificationDetails? details, String? body, String? title, int id})>[];
  final bool _isEnabledAfterRequest;
  final bool _isPermissionGranted;

  Error? _initializeFailure;
  bool _isEnabled;

  List<String> get calls => List.unmodifiable(_calls);

  bool get isEnabled => _isEnabled;

  // The user switches notifications on or off in Android Settings.
  set isEnabled(bool value) {
    _calls.add('settings:$value');
    _isEnabled = value;
  }

  List<AndroidNotificationChannel> get channels => List.unmodifiable(_channels);

  List<({AndroidNotificationDetails? details, String? body, String? title, int id})> get shown => List.unmodifiable(_shown);

  @override
  Future<bool> initialize({
    required AndroidInitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback? onDidReceiveBackgroundNotificationResponse,
  }) async {
    _calls.add('initialize:${settings.defaultIcon}');
    final failure = _initializeFailure;
    _initializeFailure = null;
    if (failure != null) throw failure;
    return true;
  }

  @override
  Future<void> createNotificationChannel(AndroidNotificationChannel notificationChannel) async {
    _calls.add('createNotificationChannel:${notificationChannel.id}');
    _channels.add(notificationChannel);
  }

  @override
  Future<bool?> areNotificationsEnabled() async {
    _calls.add('areNotificationsEnabled');
    return _isEnabled;
  }

  @override
  Future<bool?> requestNotificationsPermission() async {
    _calls.add('requestNotificationsPermission');
    _isEnabled = _isEnabledAfterRequest;
    return _isPermissionGranted;
  }

  @override
  Future<void> show({required int id, String? title, String? body, AndroidNotificationDetails? notificationDetails, String? payload}) async {
    _calls.add('show:$id');
    _shown.add((details: notificationDetails, body: body, title: title, id: id));
  }
}
