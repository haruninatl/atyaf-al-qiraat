import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets('keeps Variant identity and Quranic context in one semantic group',
      (tester) async {
    final semantics = tester.ensureSemantics();
    const variantId = 'variant-context-accessibility-test';
    final detail = VariantDetail(
      id: variantId,
      variantCode: 'CONTEXT-001',
      surahNumber: 1,
      ayahNumber: 4,
      ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
      descriptionEn: 'A documented reading difference.',
      readings: const [],
      insights: const [],
      rules: const [],
      claims: const [],
    );

    try {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 900);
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

      final group = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label ==
                'Variant CONTEXT-001, Surah 1, Ayah 4',
      );
      expect(group, findsOneWidget);
      expect(tester.widget<Semantics>(group).explicitChildNodes, isTrue);

      for (final value in [
        'سورة الفاتحة',
        'مَالِكِ يَوْمِ الدِّينِ',
        'A documented reading difference.',
        'CONTEXT-001',
      ]) {
        expect(
          find.descendant(of: group, matching: find.text(value)),
          findsOneWidget,
          reason: '$value should remain within the Variant context group',
        );
      }

      final englishDescription = find.descendant(
        of: group,
        matching: find.text('A documented reading difference.'),
      );
      final variantCode = find.descendant(
        of: group,
        matching: find.text('CONTEXT-001'),
      );
      for (final englishText in [englishDescription, variantCode]) {
        final directionality = find.ancestor(
          of: englishText,
          matching: find.byType(Directionality),
        ).first;
        expect(
          tester.widget<Directionality>(directionality).textDirection,
          TextDirection.ltr,
        );
      }

      final surahName = find.descendant(
        of: group,
        matching: find.text('سورة الفاتحة'),
      );
      final ayahText = find.descendant(
        of: group,
        matching: find.text('مَالِكِ يَوْمِ الدِّينِ'),
      );
      for (final arabicText in [surahName, ayahText]) {
        final directionality = find.ancestor(
          of: arabicText,
          matching: find.byType(Directionality),
        ).first;
        expect(
          tester.widget<Directionality>(directionality).textDirection,
          TextDirection.rtl,
        );
      }

      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
