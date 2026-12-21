import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/base/gateway/platform/pigeon/keep_alive_api.g.dart',
    dartPackageName: 'gh_deck',
    kotlinOut: 'android/app/src/main/kotlin/com/gh/deck/pigeon/KeepAliveApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gh.deck.pigeon', errorClassName: 'KeepAliveApiError', fileSpecificClassNameComponent: 'KeepAliveApi'),
  ),
)
@HostApi()
abstract class KeepAliveApi {
  KeepAliveStatus read();
  bool openAutoStartSettings();
  void openBatterySettings();
  void setConfirmation(KeepAliveStep step, KeepAliveConfirmation confirmation);
  void dismissIntro();
}

enum KeepAliveStep { autoStart, backgroundActivity, recentsLock }

enum KeepAliveConfirmation { confirmed, unconfirmed }

class KeepAliveStatus {
  KeepAliveStatus({
    required this.isColorOs,
    required this.isBatteryExempt,
    required this.isIntroDismissed,
    required this.confirmedSteps,
  });

  bool isColorOs;
  bool isBatteryExempt;
  bool isIntroDismissed;
  List<KeepAliveStep> confirmedSteps;
}
