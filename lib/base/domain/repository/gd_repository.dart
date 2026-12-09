import 'dart:async';

import 'package:fpdart/fpdart.dart';

import '../exceptions/gd_exception.dart';

// Mixed into repository impls so nothing throws past a repository.
mixin GDRepository {
  Future<Either<GDException, T>> guard<T>(Future<T> Function() body) async {
    try {
      return Right(await body.call());
    } on GDException catch (exception) {
      return Left(exception);
    } on Object catch (error, stackTrace) {
      return Left(GDUnknownException(error, stackTrace));
    }
  }

  // Each error becomes a Left value and the stream goes on; it ends when the source ends.
  Stream<Either<GDException, T>> guardStream<T>(Stream<T> source) => source.transform(
    StreamTransformer<T, Either<GDException, T>>.fromHandlers(
      handleData: (data, sink) => sink.add(Right(data)),
      handleError: (error, stackTrace, sink) => sink.add(Left(error is GDException ? error : GDUnknownException(error, stackTrace))),
    ),
  );
}
