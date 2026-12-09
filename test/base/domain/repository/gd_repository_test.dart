import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gh_deck/base/domain/exceptions/gd_exception.dart';
import 'package:gh_deck/base/domain/repository/gd_repository.dart';

final class _Repository with GDRepository {}

void main() {
  final repository = _Repository();
  final known = GDUnknownException(StateError('known'), StackTrace.empty);

  group('guard', () {
    test('a value becomes Right', () async {
      expect(await repository.guard(() async => 42), const Right<GDException, int>(42));
    });

    test('a GDException comes back as the same Left', () async {
      final result = await repository.guard<int>(() async => throw known);

      expect(result.getLeft().toNullable(), same(known));
    });

    test('any other error, thrown sync or async, becomes GDUnknownException with its stack trace', () async {
      final error = StateError('disk full');

      for (final body in <Future<int> Function()>[() => throw error, () async => throw error]) {
        final failure = (await repository.guard(body)).getLeft().toNullable();

        expect(failure, isA<GDUnknownException>());
        expect(failure?.error, same(error));
        expect(failure?.stackTrace, isNotNull);
      }
    });
  });

  group('guardStream', () {
    test('values become Right, errors become Left, and the stream goes on until the source closes', () async {
      const error = FormatException('bad payload');
      final source = StreamController<int>();
      final results = <Either<GDException, int>>[];
      final done = repository.guardStream(source.stream).forEach(results.add);

      source
        ..add(1)
        ..addError(error, StackTrace.empty)
        ..addError(known)
        ..add(2);
      await source.close();
      await done;

      expect(results, hasLength(4));
      expect(results[0], const Right<GDException, int>(1));
      expect(results[1].getLeft().toNullable(), const GDUnknownException(error, StackTrace.empty));
      expect(results[2].getLeft().toNullable(), same(known));
      expect(results[3], const Right<GDException, int>(2));
    });
  });
}
