import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class GDFonts {
  static const String _assetDir = 'assets/google_fonts';

  static const Map<String, String> _licenseFiles = {
    'Be Vietnam Pro': 'OFL-bevietnampro.txt',
    'JetBrains Mono': 'OFL-jetbrainsmono.txt',
    'Source Serif 4': 'OFL-sourceserif4.txt',
  };

  // Font files are bundled in assets/google_fonts/, so the app never downloads them.
  static void init() {
    GoogleFonts.config.allowRuntimeFetching = false;
    LicenseRegistry.addLicense(_licenses);
  }

  static Stream<LicenseEntry> _licenses() async* {
    for (final MapEntry(key: family, value: file) in _licenseFiles.entries) {
      yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString('$_assetDir/$file'));
    }
  }
}
