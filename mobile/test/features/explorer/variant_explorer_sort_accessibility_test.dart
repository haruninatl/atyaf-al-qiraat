import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

void main() {
  testWidgets('announces the selected Variant sort order', (tester) async {
    final semanticsHandle = tester.ensureSemantics();

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantExplorerItemsProvider.overrideWith((ref) async => const [
                  VariantExplorerItem(
                    id: 'later',
                    variantCode: 'Z-001',
                    surahNumber: 2,
                    ayahNumber: 3,
                    readingForms: ['يَعْلَمُونَ'],
                    hasMeaningInsights: false,
                  ),
                  VariantExplorerItem(
                    id: 'earlier',
                    variantCode: 'A-001',
                    surahNumber: 1,
                    ayahNumber: 4,
                    readingForms: ['مَالِكِ'],
                    hasMeaningInsights: false,
                  ),
                ]),
          ],
          child: const MaterialApp(home: VariantExplorerScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final sortSemantics = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Sort Variants',
      );
      expect(sortSemantics, findsOneWidget);
      expect(
        tester.getSemantics(sortSemantics).getSemanticsData().value,
        'Qur’anic order',
      );
      expect(
        tester.getTopLeft(find.text('A-001')).dy,
        greaterThan(tester.getTopLeft(find.text('Z-001')).dy),
      );

      await tester.tap(find.text('Qur’anic order'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Variant code').last);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(sortSemantics).getSemanticsData().value,
        'Variant code',
      );
      expect(
        tester.getTopLeft(find.text('A-001')).dy,
        lessThan(tester.getTopLeft(find.text('Z-001')).dy),
      );
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
