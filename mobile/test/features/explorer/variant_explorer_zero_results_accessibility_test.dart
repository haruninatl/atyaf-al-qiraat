import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

void main() {
  testWidgets('announces zero matching Variants as a live result count',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantExplorerItemsProvider.overrideWith(
              (ref) async => const [
                VariantExplorerItem(
                  id: 'variant-one',
                  variantCode: 'V-001',
                  surahNumber: 1,
                  ayahNumber: 4,
                  readingForms: ['مَالِكِ'],
                  hasMeaningInsights: false,
                ),
              ],
            ),
          ],
          child: const MaterialApp(home: VariantExplorerScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'no matching variant');
      await tester.pumpAndSettle();

      final count = find.text('0 Variants');
      expect(count, findsOneWidget);
      expect(
        tester.getSemantics(count).flagsCollection.isLiveRegion,
        isTrue,
      );
      expect(find.text('No matching records found.'), findsOneWidget);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
