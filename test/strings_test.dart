import 'package:flutter_test/flutter_test.dart';
import 'package:indus_pulse/l10n/strings.dart';

void main() {
  final slot = RegExp(r'\{\w+\}');
  Set<String> slots(String s) => {for (final m in slot.allMatches(s)) m[0]!};

  for (final language in AppLanguage.values) {
    test('${language.name} has every text, with the same slots', () {
      final english = AppLanguage.en.strings;
      expect(language.strings.keys.toSet(), english.keys.toSet());
      for (final key in english.keys) {
        expect(
          slots(language.strings[key]!),
          slots(english[key]!),
          reason: key,
        );
        expect(language.strings[key]!.trim(), isNotEmpty, reason: key);
      }
    });
  }

  test('Urdu and Sindhi read right to left', () {
    expect(AppLanguage.en.rtl, isFalse);
    expect(AppLanguage.ur.rtl, isTrue);
    expect(AppLanguage.sd.rtl, isTrue);
  });

  test('Urdu names the part of the day', () {
    expect(AppLanguage.ur.hour(DateTime(2026, 8, 14, 21)), 'رات 9 بجے');
    expect(AppLanguage.ur.hour(DateTime(2026, 8, 14, 6)), 'صبح 6 بجے');
  });

  test('writes midnight and noon as 12', () {
    expect(AppLanguage.en.hour(DateTime(2026, 8, 14)), '12 am');
    expect(AppLanguage.en.time(DateTime(2026, 8, 14, 12, 5)), '12:05 pm');
  });
}
