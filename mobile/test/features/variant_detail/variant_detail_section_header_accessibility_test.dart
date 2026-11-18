import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets('exposes Variant Detail section titles as semantic headers',
      (tester) async {
    final semantics = tester.ensureSemantics();
    const variantId = 'detail-section-header-test';
    final detail = VariantDetail(
      id: variantId,
      variantCode: 'HEADER-001',
      surahNumber: 1,
      ayahNumber: 4,
      ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
      readings: const [],
      insights: const [],
      rules: const [],
      claims: const [],
    );

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1000);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantDetailProvider(variantId)
              .overrideWith((ref) async => detail),
        ],
        child: const MaterialApp(
          home: VariantDetailScreen(variantId: variantId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    for (final title in [
      'Variant and Qur’anic context',
      'Reading forms',
      'Transmission context',
      'Meaning Insights',
      'Related Rules',
      'References and scholarly evidence',
    ]) {
      await tester.scrollUntilVisible(
        find.text(title),
        300,
        scrollable: scrollable,
      );
      final node = tester.getSemantics(find.text(title));
      expect(
        node.getSemanticsData().flagsCollection.isHeader,
        isTrue,
        reason: '$title should be announced as a section header',
      );
    }

    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
