import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'preserves reading forms without inferring undocumented transmission routes',
    (tester) async {
      const variantId = 'reading-without-recorded-transmission';
      const readingText = 'مَالِكِ يَوْمِ الدِّينِ';
      final detail = VariantDetail(
        id: variantId,
        variantCode: 'V-NO-ROUTE',
        surahNumber: 1,
        ayahNumber: 4,
        ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
        readings: const [
          VariantReadingDetail(
            id: 'reading-no-route',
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
            variantDetailProvider(variantId).overrideWith(
              (ref) async => detail,
            ),
          ],
          child: const MaterialApp(
            home: VariantDetailScreen(variantId: variantId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Reading forms'), 400);
      expect(find.text(readingText), findsAtLeastNWidgets(1));

      await tester.scrollUntilVisible(find.text('Transmission context'), 400);
      expect(
        find.text(
          'No transmission associations are recorded for this Variant in the current dataset. No attribution is inferred from the reading forms.',
        ),
        findsOneWidget,
      );
      expect(find.text('Nafi‘'), findsNothing);
      expect(find.text('Warsh'), findsNothing);
      expect(find.text('Tariq al-Azraq'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
