import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

void main() {
  testWidgets('shows the honest empty-dataset state', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantExplorerItemsProvider.overrideWith((ref) async => const []),
        ],
        child: const MaterialApp(home: VariantExplorerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No Variants are available to explore yet.'), findsOneWidget);
    expect(
      find.text(
        'The current local dataset does not contain any Variant records.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders Variant cards from supplied local records', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantExplorerItemsProvider.overrideWith(
            (ref) async => const [
              VariantExplorerItem(
                id: 'variant-1',
                variantCode: 'V-001',
                surahNumber: 1,
                ayahNumber: 4,
                readingForms: ['مَالِكِ', 'مَلِكِ'],
                hasMeaningInsights: true,
                descriptionEn: 'A documented reading difference.',
              ),
            ],
          ),
        ],
        child: const MaterialApp(home: VariantExplorerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('V-001'), findsOneWidget);
    expect(find.text('Reading forms'), findsOneWidget);
    expect(find.text('Surah 1 · Ayah 4'), findsOneWidget);
    expect(find.text('مَالِكِ'), findsOneWidget);
    expect(find.text('مَلِكِ'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('مَالِكِ')).dy,
      lessThan(tester.getTopLeft(find.text('Surah 1 · Ayah 4')).dy),
    );
    expect(find.text('Meaning insights'), findsOneWidget);
    expect(find.text('Documented Meaning Insights'), findsOneWidget);
    expect(find.text('A documented reading difference.'), findsOneWidget);
  });

  testWidgets('search narrows results without changing source records', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantExplorerItemsProvider.overrideWith(
            (ref) async => const [
              VariantExplorerItem(
                id: 'variant-1',
                variantCode: 'V-001',
                surahNumber: 1,
                ayahNumber: 4,
                readingForms: ['مَالِكِ', 'مَلِكِ'],
                hasMeaningInsights: false,
              ),
              VariantExplorerItem(
                id: 'variant-2',
                variantCode: 'V-002',
                surahNumber: 2,
                ayahNumber: 3,
                readingForms: ['يَعْلَمُونَ'],
                hasMeaningInsights: false,
              ),
            ],
          ),
        ],
        child: const MaterialApp(home: VariantExplorerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'مَالِكِ',
    );
    await tester.pumpAndSettle();

    expect(find.text('Surah 1 · Ayah 4'), findsOneWidget);
    expect(find.text('Surah 2 · Ayah 3'), findsNothing);
  });
}
