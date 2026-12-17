import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

void main() {
  testWidgets('announces the Surah filter purpose and selected value', (tester) async {
    final semanticsHandle = tester.ensureSemantics();

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantExplorerItemsProvider.overrideWith((ref) async => const [
                  VariantExplorerItem(
                    id: 'fatihah',
                    variantCode: 'FAT-001',
                    surahNumber: 1,
                    ayahNumber: 4,
                    readingForms: ['مَالِكِ'],
                    hasMeaningInsights: false,
                  ),
                  VariantExplorerItem(
                    id: 'baqarah',
                    variantCode: 'BAQ-001',
                    surahNumber: 2,
                    ayahNumber: 3,
                    readingForms: ['يَعْلَمُونَ'],
                    hasMeaningInsights: false,
                  ),
                ]),
          ],
          child: const MaterialApp(home: VariantExplorerScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final filterSemantics = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Filter by Surah',
      );
      expect(filterSemantics, findsOneWidget);
      expect(
        tester.getSemantics(filterSemantics).getSemanticsData().value,
        'All Surahs',
      );

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Surah 2').last);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(filterSemantics).getSemanticsData().value,
        'Surah 2',
      );
      expect(find.text('BAQ-001'), findsOneWidget);
      expect(find.text('FAT-001'), findsNothing);
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
