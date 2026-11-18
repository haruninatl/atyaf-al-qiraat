import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

void main() {
  testWidgets('exposes the search field label and guidance to assistive technology',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantExplorerItemsProvider.overrideWith(
              (ref) async => const [
                VariantExplorerItem(
                  id: 'search-accessibility',
                  variantCode: 'FAT-001',
                  surahNumber: 1,
                  ayahNumber: 4,
                  readingForms: ['مَالِكِ', 'مَلِكِ'],
                  hasMeaningInsights: false,
                ),
              ],
            ),
          ],
          child: const MaterialApp(home: VariantExplorerScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final searchField = tester.getSemantics(find.byType(TextField));
      final data = searchField.getSemanticsData();

      expect(data.label, contains('Search Variants'));
      expect(
        data.hint,
        contains('Search locations, reading forms, or descriptions'),
      );
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
