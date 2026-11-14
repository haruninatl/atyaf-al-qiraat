import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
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

  testWidgets('opens the source-traceable Variant preview', (tester) async {
    final item = developmentVariantPreviewItems.single;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantExplorerItemsProvider.overrideWith((ref) async => [item]),
          variantDetailProvider.overrideWith(
            (ref, variantId) async => buildDevelopmentVariantDetailPreview(item),
          ),
        ],
        child: const MaterialApp(home: VariantExplorerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Development preview'), findsOneWidget);
    expect(find.text('مَالِكِ يَوْمِ الدِّينِ'), findsOneWidget);
    expect(find.text('مَلِكِ يَوْمِ الدِّينِ'), findsOneWidget);

    await tester.tap(find.text('مَالِكِ يَوْمِ الدِّينِ'));
    await tester.pumpAndSettle();

    expect(find.text('Variant Detail'), findsOneWidget);
    expect(find.text('Variant and Qur’anic context'), findsOneWidget);
    expect(find.text('Reading forms'), findsOneWidget);

    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Transmission context'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('Transmission context'), findsOneWidget);
    expect(find.textContaining('نَافِعٌ'), findsOneWidget);
    expect(find.textContaining('وَرْشٌ'), findsOneWidget);
    expect(find.textContaining('طَرِيقُ الْأَزْرَقِ'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('Meaning Insights'), findsOneWidget);
    expect(find.text('tafsir_implication'), findsOneWidget);
    expect(find.textContaining('يشرح الطبري الفرق بين الْمُلْكِ والْمِلْكِ'), findsOneWidget);
    expect(find.textContaining('Al-Tabari distinguishes sovereignty and dominion'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Related Rules'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('Related Rules'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('References and scholarly evidence'), findsOneWidget);
    expect(find.textContaining('المبسوط في القراءات العشر'), findsOneWidget);
    expect(find.text('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ'), findsOneWidget);
    expect(find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'), findsOneWidget);
    expect(find.textContaining('transmission_route'), findsOneWidget);
    expect(find.textContaining('tafsir_discussion'), findsOneWidget);
  });

  testWidgets('builds the populated Explorer as a scrollable gallery', (tester) async {
    final items = List<VariantExplorerItem>.generate(
      15,
      (index) => VariantExplorerItem(
        id: 'variant-${index + 1}',
        variantCode: 'V-${(index + 1).toString().padLeft(3, '0')}',
        surahNumber: 1,
        ayahNumber: index + 1,
        readingForms: ['قِرَاءَةٌ'],
        hasMeaningInsights: false,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantExplorerItemsProvider.overrideWith((ref) async => items),
        ],
        child: const MaterialApp(home: VariantExplorerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('V-001'), findsOneWidget);
    expect(find.text('V-015'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('V-015'),
      500,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();

    expect(find.text('V-015'), findsOneWidget);
  });

}
