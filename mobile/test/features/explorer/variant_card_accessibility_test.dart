import 'dart:ui' show SemanticsAction;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_card.dart';

void main() {
  testWidgets('exposes reading forms and a tappable Variant card to assistive technology',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    var tapped = false;

    try {
      const item = VariantExplorerItem(
        id: 'variant-card-accessibility',
        variantCode: 'FAT-001',
        surahNumber: 1,
        ayahNumber: 4,
        readingForms: ['مَالِكِ', 'مَلِكِ'],
        hasMeaningInsights: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VariantCard(
              item: item,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      final cardSemantics = tester.getSemantics(find.byType(InkWell));
      final accessibleLabel = cardSemantics.getSemanticsData().label;
      expect(accessibleLabel, contains('مَالِكِ'));
      expect(accessibleLabel, contains('مَلِكِ'));
      expect(
        cardSemantics.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: 'A Variant card should be announced as an actionable item',
      );

      await tester.tap(find.byType(InkWell));
      await tester.pump();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
