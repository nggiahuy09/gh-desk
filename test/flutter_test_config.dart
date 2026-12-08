import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final comparator = goldenFileComparator;
  if (comparator is LocalFileComparator && !Platform.isLinux) {
    goldenFileComparator = _LinuxOnlyGoldenComparator(comparator.basedir.resolve('golden_test.dart'));
  }
  await testMain();
}

// Goldens are recorded on Linux to match CI; macOS rasterizes text edges differently (~2.4% of pixels),
// so other platforms skip the pixel comparison and must not overwrite the Linux files.
final class _LinuxOnlyGoldenComparator extends LocalFileComparator {
  _LinuxOnlyGoldenComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    debugPrint('Golden ${golden.path} not compared on ${Platform.operatingSystem}; CI compares it on Linux.');
    return true;
  }

  @override
  Future<void> update(Uri golden, Uint8List imageBytes) {
    throw FlutterError('Goldens are recorded on Linux. Run the CI workflow with update_goldens, or run --update-goldens in a Linux container.');
  }
}
