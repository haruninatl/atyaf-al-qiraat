import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'keeps an original Arabic source quotation distinct from its English translation or note',
    (tester) async {
      const variantId = 'source-quotation-direction-test';
      const arabicQuotation = 'نَصٌّ أَصْلِيٌّ مِنَ الْمَصْدَرِ';
      const englishTranslation = 'An English translation of the source quotation.';

      final detail = VariantDetail(
        id: variantId,
        variantCode: 'SOURCE-QUOTE-001',
        surahNumber: 1,
        ayahNumber: 4,
        ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
        readings: const [],
        insights: const [],
        rules: const [],
        claims: const [
          ScholarlyClaimDetail(
            id: 'claim-with-source-quotation',
            claimType: 'linguistic_analysis',
            subjectId: variantId,
            subjectLabel: 'Variant',
            verificationStatus: 'unreviewed',
            textEn: 'A claim supported by this source.',
            references: [
              ScholarlyReferenceDetail(
                id: 'source-reference',
                titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
                quotationAr: arabicQuotation,
                quotationEn: englishTranslation,
              ),
            ],
          ),
        ],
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

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ');
      await tester.scrollUntilVisible(
        referenceTitle,
        300,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.ensureVisible(referenceHeader);
      await tester.pumpAndSettle();
      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      final arabicFinder = find.byWidgetPredicate(
        (widget) =>
            widget is SelectableText && widget.data == arabicQuotation,
      );
      final englishFinder = find.byWidgetPredicate(
        (widget) =>
            widget is SelectableText && widget.data == englishTranslation,
      );

      expect(arabicFinder, findsOneWidget);
      expect(englishFinder, findsOneWidget);
      final arabicDirectionality = find.ancestor(
        of: arabicFinder,
        matching: find.byType(Directionality),
      ).first;
      expect(
        tester.widget<Directionality>(arabicDirectionality).textDirection,
        TextDirection.rtl,
      );
      expect(
        tester.widget<SelectableText>(englishFinder).textDirection,
        TextDirection.ltr,
      );
      expect(find.text('Original quotation'), findsOneWidget);
      expect(find.text('Translation / note'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
