import 'dart:typed_data';

import 'package:fpdart/fpdart.dart';

import '../../../../../base/domain/exceptions/gd_exception.dart';
import '../entities/installed_app_entity.dart';

abstract class AppsRepository {
  // Every app the phone's launcher lists except GH Deck, in alphabetical order.
  Future<Either<GDException, List<InstalledAppEntity>>> getApps();

  // A square PNG, sizePx wide.
  Future<Either<GDException, Uint8List>> getIcon(InstalledAppEntity app, int sizePx);

  // A Left when the app was removed or switched off after the list was read.
  Future<Either<GDException, void>> open(InstalledAppEntity app);
}
