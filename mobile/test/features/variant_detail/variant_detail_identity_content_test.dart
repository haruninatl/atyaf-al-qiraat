import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'preserves Ayah text and bilingual Variant descriptions in their own directions',
    (tester) async {
      const variantId = 'identity-bilingual-content';
      const ayahText = 'مَالِكِ يَوْمِ الدِّينِ';
      const readingText = 'مَلِكِ';
      const descriptionAr = 'اخْتِلَافٌ فِي صِيغَةِ الْقِرَاءَةِ.';
      const descriptionEn = 'A documented difference in the reading form.';

      final detail = VariantDetail(
        id: variantId,
        variantCode: 'IDENTITY-001',
        surahNumber: 1,
        ayahNumber: 4,
        ayahTextAr: ayahText,
        descriptionAr: descriptionAr,
        descriptionEn: descriptionEn,
        readings: const [
          VariantReadingDetail(
            id: 'reading-identity',
            textAr: readingText,
            transmissions: [],
          ),
        ],
        insights: const [],
        rules: const [],
        claims: const [],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantDetailProvider(variantId).overrideWith((ref) async => detail),
          ],
          child: const MaterialApp(
            home: VariantDetailScreen(variantId: variantId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final entry in const [
        (text: ayahText, direction: TextDirection.rtl),
        (text: descriptionAr, direction: TextDirection.rtl),
        (text: descriptionEn, direction: TextDirection.ltr),
      ]) {
        final finder = find.text(entry.text);
        expect(finder, findsOneWidget, reason: entry.text);
        final directionality = tester.widget<Directionality>(
          find.ancestor(
            of: finder,
            matching: find.byType(Directionality),
          ).first,
        );
        expect(directionality.textDirection, entry.direction);
      }

      expect(find.text(readingText), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'does not substitute a reading form when the complete Ayah text is unavailable',
    (tester) async {
      const variantId = 'identity-missing-ayah';
      const readingText = 'مَلِكِ يَوْمِ الدِّينِ';
      final detail = VariantDetail(
        id: variantId,
        variantCode: 'IDENTITY-002',
        surahNumber: 1,
        ayahNumber: 4,
        ayahTextAr: '',
        readings: const [
          VariantReadingDetail(
            id: 'reading-without-ayah',
            textAr: readingText,
            transmissions: [],
          ),
        ],
        insights: const [],
        rules: const [],
        claims: const [],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantDetailProvider(variantId).overrideWith((ref) async => detail),
          ],
          child: const MaterialApp(
            home: VariantDetailScreen(variantId: variantId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Ayah text is not available in the current dataset.'),
        findsOneWidget,
      );
      expect(find.text(readingText), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
