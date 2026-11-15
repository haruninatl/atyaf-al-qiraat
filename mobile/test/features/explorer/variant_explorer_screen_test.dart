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
    final item = developmentVariantPreviewItems.firstWhere((item) => item.id == 'preview-al-fatihah-1-4-malik');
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
    expect(find.textContaining('In his discussion of this verse, al-Tabari'), findsOneWidget);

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


  testWidgets('shows a phonetic Variant without inventing a semantic implication', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-fatihah-1-6-sirat',
    );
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

    expect(find.text('PREVIEW-002'), findsOneWidget);
    await tester.tap(find.text('السِّرَاطَ الْمُسْتَقِيمَ'));
    await tester.pumpAndSettle();

    expect(find.text('اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ'), findsOneWidget);
    expect(find.text('الصِّرَاطَ الْمُسْتَقِيمَ'), findsOneWidget);
    expect(find.text('السِّرَاطَ الْمُسْتَقِيمَ'), findsOneWidget);
    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('linguistic_observation'), findsOneWidget);
    // The linguistic claim is attached to the Meaning Insight and is rendered
    // with its supporting evidence there, not repeated in the references list.
    expect(find.textContaining('linguistic_analysis'), findsOneWidget);
    expect(
      find.textContaining('this source does not establish a distinct semantic'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Related Rules'),
      350,
      scrollable: detailScroll,
    );
    expect(
      find.text('No related Rule is recorded for this Variant in the current dataset.'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.textContaining('reading_attribution'), findsOneWidget);
    // The linguistic claim's source is rendered under Meaning Insights; only the
    // separate reading-attribution source is repeated in this evidence section.
    expect(find.textContaining('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ'), findsOneWidget);
  });


  testWidgets('shows complementary lexical and tafsir implications', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-baqarah-2-259-nunshiru',
    );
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

    expect(find.text('PREVIEW-003'), findsOneWidget);
    await tester.tap(find.text('كَيْفَ نُنْشِرُهَا'));
    await tester.pumpAndSettle();

    expect(find.textContaining('وَانْظُرْ إِلَى الْعِظَامِ'), findsOneWidget);
    expect(find.text('كَيْفَ نُنْشِرُهَا'), findsOneWidget);
    expect(find.text('كَيْفَ نُنْشِزُهَا'), findsOneWidget);

    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('tafsir_implication'), findsOneWidget);
    expect(find.textContaining('These are complementary descriptions'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.textContaining('reading_attribution'), findsNWidgets(2));
    expect(find.textContaining('tafsir_discussion'), findsOneWidget);
    expect(find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'), findsNWidgets(3));
  });

  testWidgets('distinguishes the two Al-Baqarah 2:222 forms without overstating attribution', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-baqarah-2-222-yathurna',
    );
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

    expect(find.text('PREVIEW-004'), findsOneWidget);
    await tester.tap(find.text('حَتَّىٰ يَطْهُرْنَ'));
    await tester.pumpAndSettle();

    expect(find.text('حَتَّىٰ يَطْهُرْنَ'), findsOneWidget);
    expect(find.text('حَتَّىٰ يَطَّهَّرْنَ'), findsOneWidget);
    expect(find.textContaining('وَلَا تَقْرَبُوهُنَّ'), findsOneWidget);

    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('tafsir_implication'), findsOneWidget);
    expect(find.textContaining('That preference is al-Tabari’s exegetical judgment'), findsOneWidget);
    expect(find.textContaining('linguistic_analysis'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.textContaining('reading_attribution'), findsNWidgets(2));
    expect(find.textContaining('tafsir_discussion'), findsOneWidget);
    expect(
      find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'),
      findsWidgets,
    );
  });

  testWidgets('preserves both Al-Imran 3:146 reading explanations and Tabari preference', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-imran-3-146-qatala',
    );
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

    expect(find.text('PREVIEW-005'), findsOneWidget);
    await tester.tap(find.text('قَاتَلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ'));
    await tester.pumpAndSettle();

    expect(find.textContaining('وَكَأَيِّنْ مِنْ نَبِيٍّ'), findsOneWidget);
    final detail = buildDevelopmentVariantDetailPreview(item);
    expect(
      detail.readings.map((reading) => reading.textAr),
      containsAll([
        'قَاتَلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ',
        'قُتِلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ',
      ]),
    );
    expect(find.textContaining('قَاتَلَ'), findsWidgets);

    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('tafsir_implication'), findsOneWidget);
    expect(
      find.textContaining('This is his exegetical preference, not a reported consensus'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.textContaining('reading_attribution'), findsNWidgets(2));
    expect(find.textContaining('tafsir_discussion'), findsOneWidget);
    expect(find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'), findsWidgets);
  });


  testWidgets('distinguishes the imperative and indicative readings in Al-Baqarah 2:125', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-baqarah-2-125-ittakhidhu',
    );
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
    );    await tester.pumpAndSettle();

    expect(find.text('PREVIEW-006'), findsOneWidget);
    await tester.tap(find.text('وَاتَّخِذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى'));
    await tester.pumpAndSettle();

    final detail = buildDevelopmentVariantDetailPreview(item);
    expect(detail.readings.map((reading) => reading.textAr), containsAll([
      'وَاتَّخِذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
      'وَاتَّخَذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
    ]));
    expect(find.textContaining('وَاتَّخِذُوا'), findsWidgets);

    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('tafsir_implication'), findsOneWidget);
    expect(find.textContaining('command versus report'), findsOneWidget);
    expect(find.textContaining('not a denial of the other reading'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.textContaining('reading_attribution'), findsNWidgets(2));
    expect(find.textContaining('tafsir_discussion'), findsOneWidget);
    expect(find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'), findsWidgets);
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


  testWidgets('preserves plural and singular readings and the tafsir range for Al-Baqarah 2:285', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-baqarah-2-285-kutub',
    );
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

    expect(find.text('PREVIEW-007'), findsOneWidget);
    await tester.tap(find.text('وَكُتُبِهِ وَرُسُلِهِ'));
    await tester.pumpAndSettle();

    final detail = buildDevelopmentVariantDetailPreview(item);
    expect(detail.readings.map((reading) => reading.textAr), containsAll([
      'وَكُتُبِهِ',
      'وَكِتَابِهِ',
    ]));
    expect(find.textContaining('وَكُتُبِهِ'), findsWidgets);
    expect(find.textContaining('وَكِتَابِهِ'), findsWidgets);

    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('tafsir_implication'), findsOneWidget);
    expect(find.textContaining('generic-singular explanation'), findsOneWidget);
    expect(find.textContaining('Al-Tabari prefers the plural'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.textContaining('reading_attribution'), findsNWidgets(2));
    expect(find.textContaining('tafsir_discussion'), findsOneWidget);
    expect(find.text('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ'), findsNWidgets(2));
    expect(find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'), findsWidgets);
  });

  testWidgets('preserves the grammatical and number variants in Al-Baqarah 2:184', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-baqarah-2-184-miskin',
    );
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

    expect(find.text('PREVIEW-008'), findsOneWidget);
    await tester.tap(find.text('فِدْيَةُ طَعَامِ مَسَاكِينَ'));
    await tester.pumpAndSettle();

    final detail = buildDevelopmentVariantDetailPreview(item);
    expect(detail.readings.map((reading) => reading.textAr), containsAll([
      'فِدْيَةُ طَعَامِ مَسَاكِينَ',
      'فِدْيَةٌ طَعَامُ مَسَاكِينَ',
      'فِدْيَةٌ طَعَامُ مِسْكِينٍ',
    ]));
    expect(find.textContaining('مَسَاكِينَ'), findsWidgets);
    expect(find.textContaining('مِسْكِينٍ'), findsWidgets);

    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('tafsir_implication'), findsOneWidget);
    expect(find.textContaining('Al-Tabari explains the singular'), findsNWidgets(2));
    expect(find.textContaining('it should not be turned into a claim'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.textContaining('reading_attribution'), findsNWidgets(3));
    expect(find.textContaining('tafsir_discussion'), findsOneWidget);
    expect(find.text('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ'), findsNWidgets(3));
    expect(find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'), findsOneWidget);
  });


  testWidgets('records the morphological forms in Al-Baqarah 2:132 without inventing a semantic distinction', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-baqarah-2-132-awsa',
    );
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

    expect(find.text('PREVIEW-009'), findsOneWidget);
    await tester.tap(find.text('وَأَوْصَىٰ بِهَا إِبْرَاهِيمُ بَنِيهِ'));
    await tester.pumpAndSettle();

    final detail = buildDevelopmentVariantDetailPreview(item);
    expect(detail.readings.map((reading) => reading.textAr), containsAll([
      'وَأَوْصَىٰ',
      'وَوَصَّىٰ',
    ]));
    expect(find.text('Variant Detail'), findsOneWidget);

    final detailScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Reading forms'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('Reading forms'), findsOneWidget);
    expect(find.textContaining('أَوْصَى'), findsWidgets);
    expect(find.textContaining('وَصَّى'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Meaning Insights'),
      350,
      scrollable: detailScroll,
    );
    expect(find.text('linguistic_observation'), findsOneWidget);
    expect(
      find.textContaining('not asserting a separate semantic implication'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('References and scholarly evidence'),
      350,
      scrollable: detailScroll,
    );
    expect(find.textContaining('reading_attribution'), findsNWidgets(2));
    expect(find.textContaining('linguistic_analysis'), findsOneWidget);
    expect(find.text('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ'), findsNWidgets(2));
    expect(find.text('مَعَالِمُ التَّنْزِيلِ'), findsOneWidget);
  });


}
