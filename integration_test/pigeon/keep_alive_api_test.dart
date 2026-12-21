import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/gateway/platform/pigeon/keep_alive_api.g.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'keep-alive confirmations can be saved and cleared independently',
    (_) async {
      final api = KeepAliveApi();
      final before = await api.read();
      const step = KeepAliveStep.autoStart;
      final wasConfirmed = before.confirmedSteps.contains(step);
      try {
        await api.setConfirmation(step, wasConfirmed ? KeepAliveConfirmation.unconfirmed : KeepAliveConfirmation.confirmed);
        final after = await api.read();
        expect(after.confirmedSteps.contains(step), !wasConfirmed);
        expect(
          after.confirmedSteps.where((value) => value != step),
          before.confirmedSteps.where((value) => value != step),
        );
        expect(after.isIntroDismissed, before.isIntroDismissed);
      } finally {
        await api.setConfirmation(step, wasConfirmed ? KeepAliveConfirmation.confirmed : KeepAliveConfirmation.unconfirmed);
      }
    },
    skip: defaultTargetPlatform != TargetPlatform.android,
  );
}
