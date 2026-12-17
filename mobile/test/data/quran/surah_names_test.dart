import 'package:flutter_test/flutter_test.dart';
import 'package:atyafalqiraat/data/quran/surah_names.dart';

void main() {
  group('Arabic Surah names', () {
    test('resolves the first and final Surahs', () {
      expect(arabicSurahNameForNumber(1), 'الفاتحة');
      expect(arabicSurahNameForNumber(114), 'الناس');
    });

    test('returns null for numbers outside the Qur\'anic range', () {
      expect(arabicSurahNameForNumber(0), isNull);
      expect(arabicSurahNameForNumber(115), isNull);
    });
  });
}
