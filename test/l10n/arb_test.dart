import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// gen-l10n silently falls back to English for a key missing in app_vi.arb, so parity is checked here.
void main() {
  final english = _readArb('lib/l10n/app_en.arb');
  final vietnamese = _readArb('lib/l10n/app_vi.arb');
  final englishMessages = _messages(english);
  final vietnameseMessages = _messages(vietnamese);

  test('both locales have exactly the same keys', () {
    expect(vietnameseMessages.keys.toSet(), englishMessages.keys.toSet());
  });

  test('every Vietnamese message uses each placeholder its English key declares', () {
    for (final MapEntry(:key, :value) in vietnameseMessages.entries) {
      for (final name in _declaredPlaceholders(english, key)) {
        expect(RegExp('\\{${RegExp.escape(name)}[},]').hasMatch(value), isTrue, reason: '$key must use {$name}');
      }
    }
  });

  test('no message is empty', () {
    for (final MapEntry(:key, :value) in {...englishMessages, ...vietnameseMessages}.entries) {
      expect(value.trim(), isNotEmpty, reason: key);
    }
  });
}

Map<String, Object?> _readArb(String path) {
  final Object? json = jsonDecode(File(path).readAsStringSync());
  if (json is! Map<String, Object?>) throw FormatException('$path is not a JSON object');
  return json;
}

// Messages only: `@key` metadata and `@@locale` are skipped.
Map<String, String> _messages(Map<String, Object?> arb) => {
  for (final MapEntry(:key, :value) in arb.entries)
    if (!key.startsWith('@')) key: value is String ? value : throw FormatException('"$key" is not a string'),
};

// Names come from `@key.placeholders`, because ICU branch text like `charging{Charging}` looks like a placeholder.
Set<String> _declaredPlaceholders(Map<String, Object?> arb, String key) => switch (arb['@$key']) {
  {'placeholders': final Map<String, Object?> placeholders} => placeholders.keys.toSet(),
  _ => const {},
};
