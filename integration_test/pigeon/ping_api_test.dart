import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/ping_api.g.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'the Kotlin side answers ping with pong',
    (_) async => expect(await PingApi().ping(), 'pong'),
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}
