import 'package:fpdart/fpdart.dart';

import '../exceptions/gd_exception.dart';

mixin GDUseCase<Input, Output> {
  Future<Either<GDException, Output>> execute(Input input);
}

// Failures arrive as Left values; the stream itself never errors.
mixin GDStreamUseCase<Input, Output> {
  Stream<Either<GDException, Output>> execute(Input input);
}
