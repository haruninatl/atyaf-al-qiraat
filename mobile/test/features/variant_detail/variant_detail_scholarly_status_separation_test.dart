import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'keeps Meaning Insight interpretation status distinct from claim verification status',
    (tester) async {
      final detail = VariantDetail(
        id: 'variant-status-separation',
        variantCode: 'V-STATUS',
        surahNumber: 1,
        ayahNumber: 4,
        ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
        readings: const [],
        insights: const [
          MeaningInsightDetail(
            id: 'insight-status',
            type: 'tafsir_discussion',
            interpretationStatus: 'provisional',
            claims: [
              ScholarlyClaimDetail(
                id: 'claim-status',
                claimType: 'tafsir_discussion',
                subjectId: 'insight-status',
                subjectLabel: 'Meaning Insight',
                verificationStatus: 'verified',
                references: [],
                textEn: 'A separately verified source claim.',
              ),
            ],
          ),
        ],
        rules: const [],
        claims: const [
          ScholarlyClaimDetail(
            id: 'claim-status',
            claimType: 'tafsir_discussion',
            subjectId: 'insight-status',
            subjectLabel: 'Meaning Insight',
            verificationStatus: 'verified',
            references: [],
            textEn: 'A separately verified source claim.',
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantDetailProvider(detail.id).overrideWith(
              (ref) async => detail,
            ),
          ],
          child: MaterialApp(
            home: VariantDetailScreen(variantId: detail.id),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Meaning Insights'), 400);
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Provisional'), findsOneWidget);
      expect(find.bySemanticsLabel('Tafsir Discussion'), findsNWidgets(2));
      expect(find.bySemanticsLabel('Verification: Verified'), findsOneWidget);
      expect(find.text('verified'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
