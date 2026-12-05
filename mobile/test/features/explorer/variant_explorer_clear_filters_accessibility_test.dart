import 'dart:ui' show SemanticsAction;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

void main() {
  testWidgets('exposes an actionable clear-search-and-filters control', (tester) async {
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

      await tester.enterText(find.byType(TextField), 'no matching variant');
      await tester.pumpAndSettle();
      expect(find.text('0 Variants'), findsOneWidget);

      final clearControl = find.text('Clear search and filters');
      expect(clearControl, findsOneWidget);
      expect(
        tester
            .getSemantics(clearControl)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );

      await tester.tap(clearControl);
      await tester.pumpAndSettle();

      expect(find.text('Clear search and filters'), findsNothing);
      expect(find.text('2 Variants'), findsOneWidget);
      expect(find.text('FAT-001'), findsOneWidget);
      expect(find.text('BAQ-001'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
