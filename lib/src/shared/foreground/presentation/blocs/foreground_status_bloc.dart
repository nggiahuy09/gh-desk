import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../base/gateway/foreground/gd_foreground_service.dart';
import '../../../../../base/gateway/foreground/gd_foreground_status.dart';

enum _ForegroundStatusEvent { watch }

final class ForegroundStatusBloc extends Bloc<_ForegroundStatusEvent, GDForegroundStatus> {
  ForegroundStatusBloc() : super(GDForegroundStatus.checking) {
    on<_ForegroundStatusEvent>((event, emit) async {
      await emit.forEach(
        GDForegroundService().watchStatus(),
        onData: (status) => status,
        onError: (error, stackTrace) {
          addError(error, stackTrace);
          return GDForegroundStatus.unavailable;
        },
      );
    });
    add(_ForegroundStatusEvent.watch);
  }
}
