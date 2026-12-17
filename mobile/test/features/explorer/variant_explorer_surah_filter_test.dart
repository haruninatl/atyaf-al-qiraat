import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

Future<void> pumpExplorer(
  WidgetTester tester, {
  required List<VariantExplorerItem> items,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        variantExplorerItemsProvider.overrideWith((ref) async => items),
      ],
      child: const MaterialApp(home: VariantExplorerScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Surah filter offers only available Surahs and narrows Variants',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'fatihah-variant',
          variantCode: 'V-FATIHAH',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'baqarah-variant',
          variantCode: 'V-BAQARAH',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'baqarah-variant-2',
          variantCode: 'V-BAQARAH-2',
          surahNumber: 2,
          ayahNumber: 5,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    expect(find.text('Surah'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();

    expect(find.text('Surah 1'), findsWidgets);
    expect(find.text('Surah 2'), findsWidgets);
    expect(find.text('Surah 3'), findsNothing);

    await tester.tap(find.text('Surah 2').last);
    await tester.pumpAndSettle();

    expect(find.text('V-BAQARAH'), findsOneWidget);
    expect(find.text('V-BAQARAH-2'), findsOneWidget);
    expect(find.text('V-FATIHAH'), findsNothing);
  });

  testWidgets('Surah filter is hidden when all Variants share one Surah',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'first',
          variantCode: 'V-001',
          surahNumber: 1,
          ayahNumber: 1,
          readingForms: ['قِرَاءَةٌ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'second',
          variantCode: 'V-002',
          surahNumber: 1,
          ayahNumber: 2,
          readingForms: ['قِرَاءَةٌ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    expect(find.text('Surah'), findsNothing);
    expect(find.text('V-001'), findsOneWidget);
    expect(find.text('V-002'), findsOneWidget);
  });
}
