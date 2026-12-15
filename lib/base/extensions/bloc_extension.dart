import 'package:flutter_bloc/flutter_bloc.dart';

extension GDBlocExtension<E> on Bloc<E, Object?> {
  // For events added after async work: the bloc may have closed in the meantime, and add() would then throw.
  void maybeAdd(E event) {
    if (!isClosed) add(event);
  }
}
