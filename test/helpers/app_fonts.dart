import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gh_deck/base/define/theme/gd_colors.dart';
import 'package:gh_deck/base/define/theme/gd_text_styles.dart';
import 'package:google_fonts/google_fonts.dart';

// The Remix icon font as the remixicon package declares it; the family name is the one RemixIcons.* asks for.
const _iconFontFamily = 'packages/remixicon/remix';
const _iconFontAsset = 'packages/remixicon/fonts/remix.ttf';

// Loads the app's real text and icon fonts before the first frame, instead of the square test font and blank icons,
// so layout and golden tests measure and draw the screen as the phone does. Call it before pumpWidget.
Future<void> loadAppFonts(WidgetTester tester) async {
  // Building the text styles starts loading every Google font the theme uses.
  GDTextStyles.from(GDColors.lock);
  await tester.runAsync(() async {
    await GoogleFonts.pendingFonts();
    await (FontLoader(_iconFontFamily)..addFont(rootBundle.load(_iconFontAsset))).load();
  });
}
