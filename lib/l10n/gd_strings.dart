import 'package:flutter/widgets.dart';

import 'gen/gd_localizations.dart';

export 'gen/gd_localizations.dart';

extension GDStringsContext on BuildContext {
  GDLocalizations get gdStrings => GDLocalizations.of(this);
}
