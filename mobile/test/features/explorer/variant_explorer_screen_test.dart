import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

Future<void> pumpExplorer(
  WidgetTester tester, {
  required List<VariantExplorerItem> items,
  Future<VariantDetail> Function(String variantId)? detailLoader,
  double textScaleFactor = 1.0,
  bool searchMode = false,
}) async {
  final overrides = [
    variantExplorerItemsProvider.overrideWith((ref) async => items),
    if (detailLoader != null)
      variantDetailProvider.overrideWith(
        (ref, variantId) => detailLoader(variantId),
      ),
  ];

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        home: VariantExplorerScreen(searchMode: searchMode),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScaleFactor),
          ),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openDetail(
  WidgetTester tester,
  VariantExplorerItem item,
) async {
  await tester.tap(find.text(item.readingForms.first));
  await tester.pumpAndSettle();
  expect(find.text('Variant Detail'), findsOneWidget);
}

Future<void> scrollToDetailSection(
  WidgetTester tester,
  String sectionTitle,
) async {
  final detailScroll = find.byType(Scrollable).last;
  await tester.scrollUntilVisible(
    find.text(sectionTitle),
    350,
    scrollable: detailScroll,
  );
  expect(find.text(sectionTitle), findsOneWidget);
}

void main() {
  testWidgets('dedicated Search mode presents Arabic context and focuses the query field',
      (tester) async {
    await pumpExplorer(
      tester,
      searchMode: true,
      items: const [
        VariantExplorerItem(
          id: 'search-mode-match',
          variantCode: 'SEARCH-001',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ', 'مَلِكِ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'search-mode-other',
          variantCode: 'SEARCH-002',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    expect(find.text('Search'), findsOneWidget);
    expect(find.text('البحث في الاختلافات القرائية'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).autofocus, isTrue);

    await tester.enterText(find.byType(TextField), 'مالك');
    await tester.pumpAndSettle();

    expect(find.text('SEARCH-001'), findsOneWidget);
    expect(find.text('SEARCH-002'), findsNothing);
    expect(tester.takeException(), isNull);
  });


  testWidgets('shows the honest empty-dataset state', (tester) async {
    await pumpExplorer(tester, items: const []);

    expect(find.text('No Variants are available to explore yet.'), findsOneWidget);
    expect(
      find.text(
        'The current local dataset does not contain any Variant records.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders Variant cards from supplied local records', (tester) async {
    await pumpExplorer(
      tester,
      items: const [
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
    );

    expect(find.text('V-001'), findsOneWidget);
    expect(find.text('Reading forms'), findsOneWidget);
    expect(find.text('سورة الفاتحة'), findsOneWidget);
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

  testWidgets('filters to Variants with recorded transmission information', (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'with-transmission',
          variantCode: 'V-WITH-TRANSMISSION',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
          hasTransmissionInfo: true,
        ),
        VariantExplorerItem(
          id: 'without-transmission',
          variantCode: 'V-WITHOUT-TRANSMISSION',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final filter = find.text('Recorded transmission information');
    expect(filter, findsOneWidget);
    await tester.tap(filter);
    await tester.pumpAndSettle();

    expect(find.text('V-WITH-TRANSMISSION'), findsOneWidget);
    expect(find.text('V-WITHOUT-TRANSMISSION'), findsNothing);

    await tester.tap(filter);
    await tester.pumpAndSettle();
    expect(find.text('V-WITH-TRANSMISSION'), findsOneWidget);
    expect(find.text('V-WITHOUT-TRANSMISSION'), findsOneWidget);
  });

  testWidgets('exposes the transmission filter selected state to screen readers', (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      await pumpExplorer(
        tester,
        items: const [
          VariantExplorerItem(
            id: 'with-transmission',
            variantCode: 'V-SEMANTICS-TRANSMISSION',
            surahNumber: 1,
            ayahNumber: 4,
            readingForms: ['مَالِكِ'],
            hasMeaningInsights: false,
            hasTransmissionInfo: true,
          ),
          VariantExplorerItem(
            id: 'without-transmission',
            variantCode: 'V-SEMANTICS-NO-TRANSMISSION',
            surahNumber: 2,
            ayahNumber: 3,
            readingForms: ['يَعْلَمُونَ'],
            hasMeaningInsights: false,
          ),
        ],
      );

      final filter = find.bySemanticsLabel('Recorded transmission information');
      expect(filter, findsOneWidget);
      expect(
        tester.getSemantics(filter).flagsCollection.isSelected.toString(),
        'Tristate.isFalse',
      );

      await tester.tap(find.text('Recorded transmission information'));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(filter).flagsCollection.isSelected.toString(),
        'Tristate.isTrue',
      );
      expect(find.text('V-SEMANTICS-TRANSMISSION'), findsOneWidget);
      expect(find.text('V-SEMANTICS-NO-TRANSMISSION'), findsNothing);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('exposes the Meaning Insight filter selected state to screen readers', (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      await pumpExplorer(
        tester,
        items: const [
          VariantExplorerItem(
            id: 'with-meaning-insight',
            variantCode: 'V-SEMANTICS-MEANING',
            surahNumber: 1,
            ayahNumber: 4,
            readingForms: ['مَالِكِ'],
            hasMeaningInsights: true,
          ),
          VariantExplorerItem(
            id: 'without-meaning-insight',
            variantCode: 'V-SEMANTICS-NO-MEANING',
            surahNumber: 2,
            ayahNumber: 3,
            readingForms: ['يَعْلَمُونَ'],
            hasMeaningInsights: false,
          ),
        ],
      );

      final filter = find.bySemanticsLabel('Documented Meaning Insights');
      expect(filter, findsOneWidget);
      expect(
        tester.getSemantics(filter).flagsCollection.isSelected.toString(),
        'Tristate.isFalse',
      );

      await tester.tap(find.text('Documented Meaning Insights'));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(filter).flagsCollection.isSelected.toString(),
        'Tristate.isTrue',
      );
      expect(find.text('V-SEMANTICS-MEANING'), findsOneWidget);
      expect(find.text('V-SEMANTICS-NO-MEANING'), findsNothing);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('exposes sort and Surah filter labels to screen readers',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      await pumpExplorer(
        tester,
        items: const [
          VariantExplorerItem(
            id: 'sort-surah-one',
            variantCode: 'V-SORT-SURAH-1',
            surahNumber: 1,
            ayahNumber: 4,
            readingForms: ['مَالِكِ'],
            hasMeaningInsights: false,
          ),
          VariantExplorerItem(
            id: 'sort-surah-two',
            variantCode: 'V-SORT-SURAH-2',
            surahNumber: 2,
            ayahNumber: 3,
            readingForms: ['يَعْلَمُونَ'],
            hasMeaningInsights: false,
          ),
        ],
      );

      expect(find.bySemanticsLabel(RegExp(r'Sort Variants')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'Filter by Surah')), findsOneWidget);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('exposes the selected sort and Surah values in the semantics tree',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      await pumpExplorer(
        tester,
        items: const [
          VariantExplorerItem(
            id: 'selected-sort-surah-one',
            variantCode: 'V-SELECTED-1',
            surahNumber: 1,
            ayahNumber: 4,
            readingForms: ['مَالِكِ'],
            hasMeaningInsights: false,
          ),
          VariantExplorerItem(
            id: 'selected-sort-surah-two',
            variantCode: 'V-SELECTED-2',
            surahNumber: 2,
            ayahNumber: 3,
            readingForms: ['يَعْلَمُونَ'],
            hasMeaningInsights: false,
          ),
        ],
      );

      expect(find.bySemanticsLabel(RegExp(r'Qur’anic order')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'All')), findsOneWidget);

      await tester.tap(find.text('Qur’anic order'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Variant code').last);
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp(r'Variant code')), findsOneWidget);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Surah 2').last);
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp(r'Surah 2')).last, findsOneWidget);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('provides a persistent label for the Variant search field', (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'search-label-variant',
          variantCode: 'V-SEARCH-LABEL',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.decoration?.labelText, 'Search Variants');
    expect(
      field.decoration?.hintText,
      'Search locations, reading forms, transmission names, or sources',
    );
  });

  testWidgets('announces changing Explorer result counts to screen readers', (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      await pumpExplorer(
        tester,
        items: const [
          VariantExplorerItem(
            id: 'count-one',
            variantCode: 'V-COUNT-1',
            surahNumber: 1,
            ayahNumber: 4,
            readingForms: ['مَالِكِ'],
            hasMeaningInsights: false,
          ),
          VariantExplorerItem(
            id: 'count-two',
            variantCode: 'V-COUNT-2',
            surahNumber: 2,
            ayahNumber: 3,
            readingForms: ['يَعْلَمُونَ'],
            hasMeaningInsights: false,
          ),
        ],
      );

      final initialCount = find.text('2 Variants');
      expect(initialCount, findsOneWidget);
      expect(
        tester.getSemantics(initialCount).flagsCollection.isLiveRegion,
        isTrue,
      );

      await tester.enterText(find.byType(TextField), 'مالك');
      await tester.pumpAndSettle();

      final updatedCount = find.text('1 Variant');
      expect(updatedCount, findsOneWidget);
      expect(
        tester.getSemantics(updatedCount).flagsCollection.isLiveRegion,
        isTrue,
      );
      expect(find.text('V-COUNT-1'), findsOneWidget);
      expect(find.text('V-COUNT-2'), findsNothing);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('exposes the Variant search label to screen readers', (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      await pumpExplorer(
        tester,
        items: const [
          VariantExplorerItem(
            id: 'search-semantics-variant',
            variantCode: 'V-SEARCH-SEMANTICS',
            surahNumber: 1,
            ayahNumber: 4,
            readingForms: ['مَالِكِ'],
            hasMeaningInsights: false,
          ),
        ],
      );

      expect(find.bySemanticsLabel(RegExp(r'Search Variants')), findsOneWidget);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('search narrows results without changing source records', (tester) async {
    await pumpExplorer(
      tester,
      items: const [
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
    );

    await tester.enterText(find.byType(TextField), 'مَالِكِ');
    await tester.pumpAndSettle();

    expect(find.text('Surah 1 · Ayah 4'), findsOneWidget);
    expect(find.text('Surah 2 · Ayah 3'), findsNothing);
  });

  testWidgets('matches unvocalized Arabic without changing displayed source text', (tester) async {
    await pumpExplorer(
      tester,
      items: const [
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
    );

    await tester.enterText(find.byType(TextField), 'مالك');
    await tester.pumpAndSettle();

    expect(find.text('Surah 1 · Ayah 4'), findsOneWidget);
    expect(find.text('Surah 2 · Ayah 3'), findsNothing);
    expect(find.text('مَالِكِ'), findsOneWidget);
    expect(find.text('مَلِكِ'), findsOneWidget);
  });

  testWidgets('search includes transmission, Rule, and reference metadata', (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'transmission-variant',
          variantCode: 'V-TRANSMISSION',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
          searchableMetadata: ['نافع', 'ورش', 'الأزرق'],
        ),
        VariantExplorerItem(
          id: 'rule-variant',
          variantCode: 'V-RULE',
          surahNumber: 2,
          ayahNumber: 10,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
          searchableMetadata: ['الإدغام الكبير', 'idgham-kabir'],
        ),
        VariantExplorerItem(
          id: 'reference-variant',
          variantCode: 'V-REFERENCE',
          surahNumber: 3,
          ayahNumber: 20,
          readingForms: ['قِرَاءَةٌ'],
          hasMeaningInsights: false,
          searchableMetadata: ['النشر في القراءات العشر', 'ابن الجزري'],
        ),
      ],
    );

    final searchField = find.byType(TextField);

    await tester.enterText(searchField, 'ورش');
    await tester.pumpAndSettle();
    expect(find.text('V-TRANSMISSION'), findsOneWidget);
    expect(find.text('V-RULE'), findsNothing);
    expect(find.text('V-REFERENCE'), findsNothing);

    await tester.enterText(searchField, 'الإدغام الكبير');
    await tester.pumpAndSettle();
    expect(find.text('V-RULE'), findsOneWidget);
    expect(find.text('V-TRANSMISSION'), findsNothing);
    expect(find.text('V-REFERENCE'), findsNothing);

    await tester.enterText(searchField, 'ابن الجزري');
    await tester.pumpAndSettle();
    expect(find.text('V-REFERENCE'), findsOneWidget);
    expect(find.text('V-TRANSMISSION'), findsNothing);
    expect(find.text('V-RULE'), findsNothing);
  });

  testWidgets('does not collapse unapproved Arabic orthographic distinctions',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'alif-variant',
          variantCode: 'V-ALIF',
          surahNumber: 1,
          ayahNumber: 1,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'no-alif-variant',
          variantCode: 'V-NO-ALIF',
          surahNumber: 1,
          ayahNumber: 2,
          readingForms: ['مَلِكِ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'hamzah-variant',
          variantCode: 'V-HAMZAH',
          surahNumber: 2,
          ayahNumber: 1,
          readingForms: ['أَكَلَ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'plain-alif-variant',
          variantCode: 'V-PLAIN-ALIF',
          surahNumber: 2,
          ayahNumber: 2,
          readingForms: ['اَكَلَ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final search = find.byType(TextField);

    await tester.enterText(search, 'ملك');
    await tester.pumpAndSettle();
    expect(find.text('V-NO-ALIF'), findsOneWidget);
    expect(find.text('V-ALIF'), findsNothing);

    await tester.enterText(search, 'اكل');
    await tester.pumpAndSettle();
    expect(find.text('V-PLAIN-ALIF'), findsOneWidget);
    expect(find.text('V-HAMZAH'), findsNothing);
  });

  testWidgets('validates all five approved Arabic and location search terms', (tester) async {
    final target = VariantExplorerItem(
      id: 'variant-fatihah-1-4',
      variantCode: 'V-FATIHAH-1-4',
      surahNumber: 1,
      ayahNumber: 4,
      readingForms: const ['مَالِكِ', 'مَلِكِ'],
      hasMeaningInsights: true,
      sourceCitation: 'محمد بن جرير الطبري، جامع البيان',
      searchableMetadata: const [
        'نَافِع', 'Nafi', 'الطَّبَرِي', 'محمد بن جرير الطبري',
        'جامع البيان',
      ],
    );
    final unrelated = const VariantExplorerItem(
      id: 'variant-baqarah',
      variantCode: 'V-OTHER',
      surahNumber: 2,
      ayahNumber: 3,
      readingForms: ['يَعْلَمُونَ'],
      hasMeaningInsights: false,
    );

    await pumpExplorer(tester, items: [target, unrelated]);
    final search = find.byType(TextField);

    for (final query in ['الفاتحة', 'نافع', 'الطبري', '1:4', 'مالك']) {
      await tester.enterText(search, query);
      await tester.pumpAndSettle();
      expect(find.text('V-FATIHAH-1-4'), findsOneWidget, reason: 'query: $query');
      expect(find.text('V-OTHER'), findsNothing, reason: 'query: $query');
    }

    // Matching is derived; the original vocalized reading remains displayed.
    expect(find.text('مَالِكِ'), findsOneWidget);
    expect(find.text('مَلِكِ'), findsOneWidget);
  });

  testWidgets('opens a populated Variant Detail and navigates its shared sections', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-fatihah-1-4-malik',
    );
    await pumpExplorer(
      tester,
      items: [item],
      detailLoader: (_) async => buildDevelopmentVariantDetailPreview(item),
    );

    expect(find.text('Development preview'), findsOneWidget);
    expect(find.text('مَالِكِ يَوْمِ الدِّينِ'), findsOneWidget);
    expect(find.text('مَلِكِ يَوْمِ الدِّينِ'), findsOneWidget);

    await openDetail(tester, item);
    expect(find.text('Variant and Qur’anic context'), findsOneWidget);

    await scrollToDetailSection(tester, 'Reading forms');
    expect(find.text('مَلِكِ يَوْمِ الدِّينِ'), findsAtLeastNWidgets(1));
    expect(find.text('مَالِكِ يَوْمِ الدِّينِ'), findsAtLeastNWidgets(1));

    await scrollToDetailSection(tester, 'Transmission context');
    expect(find.textContaining('نَافِعٌ'), findsAtLeastNWidgets(1));
    expect(find.textContaining('وَرْشٌ'), findsOneWidget);
    expect(find.textContaining('طَرِيقُ الْأَزْرَقِ'), findsOneWidget);

    await scrollToDetailSection(tester, 'Meaning Insights');
    expect(find.text('Tafsir Implication'), findsOneWidget);
    expect(
      find.textContaining('يشرح الطبري الفرق بين الْمُلْكِ والْمِلْكِ'),
      findsOneWidget,
    );

    await scrollToDetailSection(tester, 'Related Rules');

    await scrollToDetailSection(tester, 'References and scholarly evidence');
    expect(find.textContaining('المبسوط في القراءات العشر'), findsOneWidget);
    expect(find.text('النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ'), findsAtLeastNWidgets(1));
    expect(
      find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'),
      findsOneWidget,
    );
    expect(find.textContaining('Transmission Route'), findsAtLeastNWidgets(1));
    expect(find.textContaining('Tafsir Discussion'), findsOneWidget);
  });

  testWidgets('clearing the query restores the full result set', (tester) async {
    await pumpExplorer(
      tester,
      items: const [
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
    );

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'مالك');
    await tester.pumpAndSettle();

    expect(find.text('V-001'), findsOneWidget);
    expect(find.text('V-002'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(searchField).controller!.text, isEmpty);
    expect(find.text('V-001'), findsOneWidget);
    expect(find.text('V-002'), findsOneWidget);
  });

  testWidgets('preserves the search query when returning from Variant Detail', (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-fatihah-1-4-malik',
    );
    await pumpExplorer(
      tester,
      items: [item],
      detailLoader: (_) async => buildDevelopmentVariantDetailPreview(item),
    );

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'مالك');
    await tester.pumpAndSettle();
    expect(find.text(item.variantCode), findsOneWidget);

    await tester.tap(find.text(item.readingForms.first));
    await tester.pumpAndSettle();
    expect(find.text('Variant Detail'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(tester.widget<TextField>(searchField).controller!.text, 'مالك');
    expect(find.text(item.variantCode), findsOneWidget);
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

    await pumpExplorer(tester, items: items);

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
  testWidgets('ranks exact reading-form and location matches before partial matches', (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'partial-reading',
          variantCode: 'V-001-PARTIAL',
          surahNumber: 1,
          ayahNumber: 2,
          readingForms: ['مَالِكِيَّةٌ'],
          hasMeaningInsights: false,
          searchableMetadata: ['مالك', 'location 1:4 source note'],
        ),
        VariantExplorerItem(
          id: 'exact-reading',
          variantCode: 'V-002-EXACT',
          surahNumber: 1,
          ayahNumber: 8,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'exact-location',
          variantCode: 'V-003-LOCATION',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['قِرَاءَةٌ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'مالك');
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('V-002-EXACT')).dy,
      lessThan(tester.getTopLeft(find.text('V-001-PARTIAL')).dy),
      reason: 'An exact normalized reading-form match precedes a partial match.',
    );

    await tester.enterText(searchField, '1:4');
    await tester.pumpAndSettle();

    expect(find.text('V-003-LOCATION'), findsOneWidget);
    expect(find.text('V-001-PARTIAL'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('V-003-LOCATION')).dy,
      lessThan(tester.getTopLeft(find.text('V-001-PARTIAL')).dy),
      reason: 'An exact location match precedes a partial metadata match.',
    );
    expect(find.text('V-002-EXACT'), findsNothing);
  });

  testWidgets('ranks exact Variant-code matches before partial metadata matches',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'partial-metadata',
          variantCode: 'V-OTHER',
          surahNumber: 1,
          ayahNumber: 2,
          readingForms: ['قِرَاءَةٌ'],
          hasMeaningInsights: false,
          searchableMetadata: ['V-TARGET', 'identifier V-TARGET in source note'],
        ),
        VariantExplorerItem(
          id: 'exact-identifier',
          variantCode: 'V-TARGET',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    await tester.enterText(find.byType(TextField), 'V-TARGET');
    await tester.pumpAndSettle();

    expect(find.text('V-TARGET').last, findsOneWidget);
    expect(find.text('V-OTHER'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('V-TARGET').last).dy,
      lessThan(tester.getTopLeft(find.text('V-OTHER')).dy),
      reason: 'An exact Variant identifier precedes a partial metadata match.',
    );
  });

  testWidgets('sorts Variants by Qur’anic location or Variant code', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'later-location',
          variantCode: 'V-A',
          surahNumber: 1,
          ayahNumber: 5,
          readingForms: ['قِرَاءَةٌ أ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'earlier-location',
          variantCode: 'V-Z',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['قِرَاءَةٌ ز'],
          hasMeaningInsights: false,
        ),
      ],
    );

    expect(
      tester.getTopLeft(find.text('V-Z')).dy,
      lessThan(tester.getTopLeft(find.text('V-A')).dy),
      reason: 'Qur’anic location is the default ordering.',
    );

    await tester.tap(find.text('Qur’anic order'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Variant code').last);
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('V-A')).dy,
      lessThan(tester.getTopLeft(find.text('V-Z')).dy),
      reason: 'Variant-code sorting is explicit and deterministic.',
    );
  });


  testWidgets('combines search, Surah, Meaning Insight, and transmission filters',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'matching',
          variantCode: 'V-MATCH',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: true,
          hasTransmissionInfo: true,
        ),
        VariantExplorerItem(
          id: 'no-meaning',
          variantCode: 'V-NO-MEANING',
          surahNumber: 1,
          ayahNumber: 5,
          readingForms: ['مَالِكِيَّةٌ'],
          hasMeaningInsights: false,
          hasTransmissionInfo: true,
        ),
        VariantExplorerItem(
          id: 'no-transmission',
          variantCode: 'V-NO-TRANSMISSION',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['مَالِكٌ'],
          hasMeaningInsights: true,
          hasTransmissionInfo: false,
        ),
      ],
    );

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Surah 1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documented Meaning Insights'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recorded transmission information'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'مالك');
    await tester.pumpAndSettle();

    expect(find.text('V-MATCH'), findsOneWidget);
    expect(find.text('V-NO-MEANING'), findsNothing);
    expect(find.text('V-NO-TRANSMISSION'), findsNothing);
  });

  testWidgets('clear search and filters restores the complete result set',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'first',
          variantCode: 'V-001',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: true,
          hasTransmissionInfo: true,
        ),
        VariantExplorerItem(
          id: 'second',
          variantCode: 'V-002',
          surahNumber: 1,
          ayahNumber: 5,
          readingForms: ['مَلِكِ'],
          hasMeaningInsights: false,
          hasTransmissionInfo: true,
        ),
        VariantExplorerItem(
          id: 'third',
          variantCode: 'V-003',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: true,
          hasTransmissionInfo: false,
        ),
      ],
    );

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Surah 1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Documented Meaning Insights'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recorded transmission information'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'لا يوجد تطابق');
    await tester.pumpAndSettle();

    expect(find.text('No Variants match these filters.'), findsOneWidget);
    await tester.tap(find.text('Clear search and filters'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty);
    expect(find.text('V-001'), findsOneWidget);
    expect(find.text('V-002'), findsOneWidget);
    expect(find.text('V-003'), findsOneWidget);
    expect(find.text('No Variants match these filters.'), findsNothing);
  });


  testWidgets('Explorer adapts without layout overflow on phone and tablet widths',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const items = [
      VariantExplorerItem(
        id: 'phone-tablet-variant',
        variantCode: 'V-RESPONSIVE',
        surahNumber: 1,
        ayahNumber: 4,
        readingForms: ['مَالِكِ', 'مَلِكِ'],
        hasMeaningInsights: true,
        hasTransmissionInfo: true,
      ),
      VariantExplorerItem(
        id: 'phone-tablet-variant-2',
        variantCode: 'V-RESPONSIVE-2',
        surahNumber: 2,
        ayahNumber: 3,
        readingForms: ['يَعْلَمُونَ'],
        hasMeaningInsights: false,
        hasTransmissionInfo: false,
      ),
    ];

    tester.view.physicalSize = const Size(360, 800);
    await pumpExplorer(tester, items: items);

    expect(find.text('V-RESPONSIVE'), findsOneWidget);
    expect(find.text('مَالِكِ'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1200, 900);
    await tester.pumpAndSettle();

    expect(find.text('V-RESPONSIVE'), findsOneWidget);
    expect(find.text('Recorded transmission information'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows a recoverable database error instead of an empty state',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantExplorerItemsProvider.overrideWith(
            (ref) async => throw StateError('database unavailable'),
          ),
        ],
        child: const MaterialApp(home: VariantExplorerScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('The local Variant data could not be loaded.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('No Variants are available to explore yet.'),
        findsNothing);
  });


  testWidgets('preserves active transmission filter and search when returning from detail',
      (tester) async {
    final item = developmentVariantPreviewItems.firstWhere(
      (item) => item.id == 'preview-al-fatihah-1-4-malik',
    );
    await pumpExplorer(
      tester,
      items: [
        item,
        const VariantExplorerItem(
          id: 'without-transmission',
          variantCode: 'V-WITHOUT-TRANSMISSION',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
        ),
      ],
      detailLoader: (_) async => buildDevelopmentVariantDetailPreview(item),
    );

    await tester.enterText(find.byType(TextField), 'مالك');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recorded transmission information'));
    await tester.pumpAndSettle();

    expect(find.text(item.variantCode), findsOneWidget);
    expect(find.text('V-WITHOUT-TRANSMISSION'), findsNothing);

    await tester.tap(find.text(item.readingForms.first));
    await tester.pumpAndSettle();
    expect(find.text('Variant Detail'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'مالك');
    final transmissionFilter = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Recorded transmission information'),
    );
    expect(transmissionFilter.selected, isTrue);
    expect(find.text(item.variantCode), findsOneWidget);
    expect(find.text('V-WITHOUT-TRANSMISSION'), findsNothing);
  });


  testWidgets('supports enlarged text and explicit Arabic and English direction',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpExplorer(
      tester,
      textScaleFactor: 1.8,
      items: const [
        VariantExplorerItem(
          id: 'rtl-text-scale',
          variantCode: 'V-RTL',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ', 'مَلِكِ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final arabicDirection = tester.widget<Directionality>(
      find.ancestor(
        of: find.text('مَالِكِ'),
        matching: find.byType(Directionality),
      ).first,
    );
    expect(arabicDirection.textDirection, TextDirection.rtl);

    final location = tester.widget<Text>(find.text('Surah 1 · Ayah 4'));
    expect(location.textDirection, TextDirection.ltr);
    expect(find.text('V-RTL'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });


  testWidgets('ranks exact Arabic Surah-and-Ayah queries before partial metadata matches',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'partial-location-metadata',
          variantCode: 'V-PARTIAL-LOCATION',
          surahNumber: 2,
          ayahNumber: 8,
          readingForms: ['قِرَاءَةٌ'],
          hasMeaningInsights: false,
          searchableMetadata: [
            'الفاتحة 4 appears in a source note',
            'سورة الفاتحة 4 appears in a source note',
          ],
        ),
        VariantExplorerItem(
          id: 'exact-arabic-location',
          variantCode: 'V-EXACT-ARABIC-LOCATION',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final searchField = find.byType(TextField);
    for (final query in ['الفاتحة 4', 'سورة الفاتحة 4']) {
      await tester.enterText(searchField, query);
      await tester.pumpAndSettle();

      expect(find.text('V-EXACT-ARABIC-LOCATION'), findsOneWidget);
      expect(find.text('V-PARTIAL-LOCATION'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('V-EXACT-ARABIC-LOCATION')).dy,
        lessThan(tester.getTopLeft(find.text('V-PARTIAL-LOCATION')).dy),
        reason: 'An exact Arabic Surah-and-Ayah query ranks before partial metadata.',
      );
    }
  });


  testWidgets('exposes Variant Detail section titles as screen-reader headings',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    try {
      final item = developmentVariantPreviewItems.firstWhere(
        (item) => item.id == 'preview-al-fatihah-1-4-malik',
      );
      await pumpExplorer(
        tester,
        items: [item],
        detailLoader: (_) async => buildDevelopmentVariantDetailPreview(item),
      );

      await openDetail(tester, item);

      const sectionTitles = [
        'Variant and Qur’anic context',
        'Reading forms',
        'Transmission context',
        'Meaning Insights',
        'Related Rules',
        'References and scholarly evidence',
      ];

      for (final title in sectionTitles) {
        await scrollToDetailSection(tester, title);
        final heading = tester.getSemantics(find.text(title).last);
        expect(
          heading.flagsCollection.isHeader,
          isTrue,
          reason: '$title should be exposed as a screen-reader heading',
        );
      }
    } finally {
      semanticsHandle.dispose();
    }
  });


  testWidgets('keeps primary Explorer touch targets at least 48 logical pixels',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'with-transmission',
          variantCode: 'V-TOUCH-1',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: true,
          hasTransmissionInfo: true,
        ),
        VariantExplorerItem(
          id: 'without-transmission',
          variantCode: 'V-TOUCH-2',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final cardTapTarget = find.ancestor(
      of: find.text('مَالِكِ'),
      matching: find.byType(InkWell),
    ).first;
    final cardSize = tester.getSize(cardTapTarget);
    expect(cardSize.width, greaterThanOrEqualTo(48));
    expect(cardSize.height, greaterThanOrEqualTo(48));

    final transmissionChip = find.widgetWithText(
      FilterChip,
      'Recorded transmission information',
    );
    final chipSize = tester.getSize(transmissionChip);
    expect(chipSize.width, greaterThanOrEqualTo(48));
    expect(chipSize.height, greaterThanOrEqualTo(48));

    await tester.enterText(find.byType(TextField), 'مالك');
    await tester.pumpAndSettle();
    final clearButton = find.byType(IconButton);
    expect(clearButton, findsOneWidget);
    final clearSize = tester.getSize(clearButton);
    expect(clearSize.width, greaterThanOrEqualTo(48));
    expect(clearSize.height, greaterThanOrEqualTo(48));
  });


  testWidgets('sets Variant card description direction from its source language',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'english-description',
          variantCode: 'V-ENGLISH-DESCRIPTION',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
          descriptionEn: 'English description.',
        ),
        VariantExplorerItem(
          id: 'arabic-description',
          variantCode: 'V-ARABIC-DESCRIPTION',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
          descriptionAr: 'وَصْفٌ بِاللُّغَةِ الْعَرَبِيَّةِ.',
        ),
      ],
    );

    final englishDescription = tester.widget<Text>(
      find.text('English description.'),
    );
    expect(englishDescription.textDirection, TextDirection.ltr);

    final arabicFinder = find.text('وَصْفٌ بِاللُّغَةِ الْعَرَبِيَّةِ.');
    await tester.ensureVisible(arabicFinder);
    await tester.pumpAndSettle();
    final arabicDescription = tester.widget<Text>(arabicFinder);
    expect(arabicDescription.textDirection, TextDirection.rtl);
  });


  testWidgets('sets search input direction for Arabic and English queries',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'search-direction',
          variantCode: 'V-SEARCH-DIRECTION',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final field = find.byType(TextField);
    expect(
      tester.widget<TextField>(field).textDirection,
      TextDirection.ltr,
    );

    await tester.enterText(field, 'مالك');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(field).textDirection,
      TextDirection.rtl,
    );

    await tester.enterText(field, 'Malik');
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(field).textDirection,
      TextDirection.ltr,
    );
  });


  testWidgets('matches Qur’anic locations entered with Arabic and Persian digits',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'arabic-digit-location',
          variantCode: 'V-ARABIC-DIGITS',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
        ),
        VariantExplorerItem(
          id: 'other-location',
          variantCode: 'V-OTHER-DIGITS',
          surahNumber: 2,
          ayahNumber: 3,
          readingForms: ['يَعْلَمُونَ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final search = find.byType(TextField);
    for (final query in ['١:٤', 'الفاتحة ٤', 'سورة الفاتحة ۴']) {
      await tester.enterText(search, query);
      await tester.pumpAndSettle();

      expect(find.text('V-ARABIC-DIGITS'), findsOneWidget,
          reason: 'query: $query');
      expect(find.text('V-OTHER-DIGITS'), findsNothing,
          reason: 'query: $query');
    }

    // Search normalization must not rewrite the displayed source text.
    expect(find.text('مَالِكِ'), findsOneWidget);
  });


  testWidgets('ranks exact Qur’anic locations entered with Arabic numerals',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'partial-arabic-numeral-location',
          variantCode: 'V-PARTIAL-ARABIC-NUMERAL',
          surahNumber: 2,
          ayahNumber: 8,
          readingForms: ['قِرَاءَةٌ'],
          hasMeaningInsights: false,
          searchableMetadata: [
            '١:٤ appears in a source note',
            'الفاتحة ٤ appears in a source note',
            'سورة الفاتحة ۴ appears in a source note',
          ],
        ),
        VariantExplorerItem(
          id: 'exact-arabic-numeral-location',
          variantCode: 'V-EXACT-ARABIC-NUMERAL',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
        ),
      ],
    );

    final search = find.byType(TextField);
    for (final query in ['١:٤', 'الفاتحة ٤', 'سورة الفاتحة ۴']) {
      await tester.enterText(search, query);
      await tester.pumpAndSettle();

      expect(find.text('V-EXACT-ARABIC-NUMERAL'), findsOneWidget,
          reason: 'query: $query');
      expect(find.text('V-PARTIAL-ARABIC-NUMERAL'), findsOneWidget,
          reason: 'query: $query');
      expect(
        tester.getTopLeft(find.text('V-EXACT-ARABIC-NUMERAL')).dy,
        lessThan(tester.getTopLeft(find.text('V-PARTIAL-ARABIC-NUMERAL')).dy),
        reason: 'Exact Qur’anic location should rank first for $query.',
      );
    }
  });



  testWidgets('ranks exact transmission and scholarly source matches first',
      (tester) async {
    await pumpExplorer(
      tester,
      items: const [
        VariantExplorerItem(
          id: 'partial-metadata-match',
          variantCode: 'A-PARTIAL-METADATA',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَالِكِ'],
          hasMeaningInsights: false,
          searchableMetadata: [
            'Nafi and Warsh transmission discussion',
            'Commentary discussing Al-Nashr fi al-Qiraat al-Ashr',
          ],
        ),
        VariantExplorerItem(
          id: 'exact-metadata-match',
          variantCode: 'Z-EXACT-METADATA',
          surahNumber: 1,
          ayahNumber: 4,
          readingForms: ['مَلِكِ'],
          hasMeaningInsights: false,
          searchableMetadata: [
            'Nafi',
            'Al-Nashr fi al-Qiraat al-Ashr',
          ],
        ),
      ],
    );

    final search = find.byType(TextField);
    for (final query in ['Nafi', 'Al-Nashr fi al-Qiraat al-Ashr']) {
      await tester.enterText(search, query);
      await tester.pumpAndSettle();

      expect(find.text('Z-EXACT-METADATA'), findsOneWidget,
          reason: 'query: $query');
      expect(find.text('A-PARTIAL-METADATA'), findsOneWidget,
          reason: 'query: $query');
      expect(
        tester.getTopLeft(find.text('Z-EXACT-METADATA')).dy,
        lessThan(tester.getTopLeft(find.text('A-PARTIAL-METADATA')).dy),
        reason: 'An exact transmission or source match should rank first.',
      );
    }
  });


}
