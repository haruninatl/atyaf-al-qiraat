import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets('shows the explanation empty state when explanation fields are blank',
      (tester) async {
    const variantId = 'blank-insight-explanation';
    const detail = VariantDetail(
      id: variantId,
      variantCode: 'TEST-BLANK-INSIGHT',
      surahNumber: 1,
      ayahNumber: 4,
      ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
      readings: [],
      insights: [
        MeaningInsightDetail(
          id: 'blank-insight',
          type: 'linguistic_observation',
          interpretationStatus: 'unreviewed',
          explanationAr: '   ',
          explanationEn: '',
          claims: [],
        ),
      ],
      rules: [],
      claims: [],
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

    const emptyMessage =
        'No explanation text is available for this insight in the current dataset.';
    await tester.scrollUntilVisible(
      find.text(emptyMessage),
      250,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(emptyMessage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
