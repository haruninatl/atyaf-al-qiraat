import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets('keeps each related Rule and its bilingual details in one semantic group',
      (tester) async {
    final semantics = tester.ensureSemantics();
    const variantId = 'related-rule-accessibility-test';
    final detail = VariantDetail(
      id: variantId,
      variantCode: 'RULE-001',
      surahNumber: 1,
      ayahNumber: 4,
      ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
      readings: const [],
      insights: const [],
      rules: const [
        RuleDetail(
          id: 'rule-one',
          nameAr: 'الْإِدْغَامُ',
          nameEn: 'Idgham',
          descriptionAr: 'إِدْخَالُ حَرْفٍ فِي حَرْفٍ.',
          descriptionEn: 'Merging one letter into another.',
        ),
        RuleDetail(
          id: 'rule-two',
          nameAr: 'الْإِظْهَارُ',
          nameEn: 'Izhar',
          descriptionAr: 'إِبْرَازُ الْحَرْفِ مِنْ مَخْرَجِهِ.',
          descriptionEn: 'Pronouncing the letter clearly.',
        ),
      ],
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
      await tester.scrollUntilVisible(find.text('Related Rules'), 400);
      await tester.pumpAndSettle();

      for (final entry in [
        (
          label: 'Related Rule: Idgham',
          arabicName: 'الْإِدْغَامُ',
          englishName: 'Idgham',
          arabicDescription: 'إِدْخَالُ حَرْفٍ فِي حَرْفٍ.',
          englishDescription: 'Merging one letter into another.',
        ),
        (
          label: 'Related Rule: Izhar',
          arabicName: 'الْإِظْهَارُ',
          englishName: 'Izhar',
          arabicDescription: 'إِبْرَازُ الْحَرْفِ مِنْ مَخْرَجِهِ.',
          englishDescription: 'Pronouncing the letter clearly.',
        ),
      ]) {
        final group = find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == entry.label,
        );
        expect(group, findsOneWidget);
        expect(tester.widget<Semantics>(group).explicitChildNodes, isTrue);

        for (final value in [
          entry.arabicName,
          entry.englishName,
          entry.arabicDescription,
          entry.englishDescription,
        ]) {
          expect(
            find.descendant(of: group, matching: find.text(value)),
            findsOneWidget,
            reason: '$value should remain within ${entry.label}',
          );
        }

        final arabicNameFinder = find.descendant(
          of: group,
          matching: find.text(entry.arabicName),
        );
        final englishDescriptionFinder = find.descendant(
          of: group,
          matching: find.text(entry.englishDescription),
        );
        expect(
          tester.widgetList<Directionality>(
            find.ancestor(of: arabicNameFinder, matching: find.byType(Directionality)),
          ).any((widget) => widget.textDirection == TextDirection.rtl),
          isTrue,
        );
        expect(
          tester.widgetList<Directionality>(
            find.ancestor(of: englishDescriptionFinder, matching: find.byType(Directionality)),
          ).any((widget) => widget.textDirection == TextDirection.ltr),
          isTrue,
        );
      }

      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
