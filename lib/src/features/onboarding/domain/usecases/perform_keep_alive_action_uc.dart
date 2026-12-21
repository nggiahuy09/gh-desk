import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../../../../../base/domain/usecase/gd_usecase.dart';
import '../entities/keep_alive_status.dart';
import '../repositories/keep_alive_repo.dart';

final class PerformKeepAliveActionUseCase with GDUseCase<KeepAliveAction, KeepAliveActionResult> {
  const PerformKeepAliveActionUseCase(this._repository);

  final KeepAliveRepository _repository;

  @override
  Future<Either<GDException, KeepAliveActionResult>> execute(KeepAliveAction input) async => switch (input) {
    OpenAutoStartAction() => (await _repository.openAutoStartSettings()).map(
      (openedDirectly) => openedDirectly ? KeepAliveActionResult.autoStartOpened : KeepAliveActionResult.autoStartFallback,
    ),
    OpenBatterySettingsAction() => (await _repository.openBatterySettings()).map((_) => KeepAliveActionResult.batterySettingsOpened),
    ConfirmKeepAliveStepAction(:final step, :final confirmed) => (await _repository.confirm(step, confirmed: confirmed)).map((_) => KeepAliveActionResult.stepConfirmed),
    DismissKeepAliveIntroAction() => (await _repository.dismissIntro()).map((_) => KeepAliveActionResult.introDismissed),
  };
}

sealed class KeepAliveAction {
  const KeepAliveAction();
}

final class OpenAutoStartAction extends KeepAliveAction {
  const OpenAutoStartAction();
}

final class OpenBatterySettingsAction extends KeepAliveAction {
  const OpenBatterySettingsAction();
}

final class ConfirmKeepAliveStepAction extends KeepAliveAction {
  const ConfirmKeepAliveStepAction(this.step, {required this.confirmed});

  final KeepAliveStep step;
  final bool confirmed;
}

final class DismissKeepAliveIntroAction extends KeepAliveAction {
  const DismissKeepAliveIntroAction();
}

enum KeepAliveActionResult { autoStartOpened, autoStartFallback, batterySettingsOpened, stepConfirmed, introDismissed }
