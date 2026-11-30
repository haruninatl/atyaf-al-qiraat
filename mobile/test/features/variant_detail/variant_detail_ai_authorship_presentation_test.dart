import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'labels only explicitly AI-generated Meaning Insights in the detail view',
    (tester) async {
      const detail = VariantDetail(
        id: 'variant-ai-labels',
        variantCode: 'V-AI-LABELS',
        surahNumber: 1,
        ayahNumber: 4,
        ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
        readings: [],
        insights: [
          MeaningInsightDetail(
            id: 'insight-ai',
            type: 'ai_generated',
            interpretationStatus: 'unreviewed',
            explanationEn: 'An explicitly AI-generated draft.',
            claims: [],
          ),
          MeaningInsightDetail(
            id: 'insight-scholarly',
            type: 'tafsir_discussion',
            interpretationStatus: 'provisional',
            explanationEn: 'A provisional tafsir discussion.',
            claims: [],
          ),
        ],
        rules: [],
        claims: [],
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

      expect(find.text('AI-generated explanation'), findsOneWidget);
      expect(find.bySemanticsLabel('Unreviewed'), findsOneWidget);
      expect(find.bySemanticsLabel('Provisional'), findsOneWidget);
      expect(find.bySemanticsLabel('AI Generated'), findsOneWidget);
      expect(find.bySemanticsLabel('ai_generated'), findsNothing);
      expect(find.text('A provisional tafsir discussion.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
