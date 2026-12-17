import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

const _variantId = 'detail-responsive-test';

final _detail = VariantDetail(
  id: _variantId,
  variantCode: 'TEST-001',
  surahNumber: 1,
  ayahNumber: 4,
  ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
  descriptionEn: 'A representative Variant detail fixture.',
  readings: const [
    VariantReadingDetail(
      id: 'reading-1',
      textAr: 'مَالِكِ يَوْمِ الدِّينِ',
      transmissions: [
        TransmissionDetail(
          associationId: 'association-1',
          qariNameAr: 'نَافِعٌ',
          qariNameEn: 'Nafi',
          riwayahNameAr: 'وَرْشٌ',
          riwayahNameEn: 'Warsh',
          tariqNameAr: 'الْأَزْرَقُ',
          tariqNameEn: 'al-Azraq',
        ),
      ],
    ),
    VariantReadingDetail(
      id: 'reading-2',
      textAr: 'مَلِكِ يَوْمِ الدِّينِ',
      transmissions: [],
    ),
  ],
  insights: const [
    MeaningInsightDetail(
      id: 'insight-1',
      type: 'linguistic_observation',
      interpretationStatus: 'unreviewed',
      explanationAr: 'مُلْحَظَةٌ لُغَوِيَّةٌ تَجْرِيبِيَّةٌ.',
      explanationEn: 'A representative linguistic observation.',
      claims: [
        ScholarlyClaimDetail(
          id: 'insight-claim-1',
          claimType: 'tafsir_discussion',
          subjectId: 'insight-1',
          subjectLabel: 'Meaning Insight',
          verificationStatus: 'source-linked',
          textAr: 'نَقْلٌ تَفْسِيرِيٌّ مُرْتَبِطٌ بِهَذِهِ الْمُلَاحَظَةِ.',
          textEn: 'A source-linked tafsir discussion for this insight.',
          references: [
            ScholarlyReferenceDetail(
              id: 'insight-reference-1',
              titleAr: 'مَصْدَرٌ تَفْسِيرِيٌّ',
              titleEn: 'Tafsir source',
              authorAr: 'مُفَسِّرٌ',
              page: '١٠٧',
              quotationAr: 'اقْتِبَاسٌ مُرْتَبِطٌ بِالْمُلَاحَظَةِ.',
            ),
          ],
        ),
      ],
    ),
  ],
  rules: const [
    RuleDetail(
      id: 'rule-1',
      nameAr: 'حُكْمٌ تَجْوِيدِيٌّ',
      nameEn: 'A recitation rule',
      descriptionEn: 'An English rule description.',
      descriptionAr: 'وَصْفٌ عَرَبِيٌّ لِلْقَاعِدَةِ.',
    ),
  ],
  claims: const [
    ScholarlyClaimDetail(
      id: 'claim-1',
      claimType: 'reading_attribution',
      subjectId: 'reading-1',
      subjectLabel: 'Reading form',
      verificationStatus: 'unreviewed',
      textAr: 'نَصٌّ عَرَبِيٌّ لِلتَّجْرِبَةِ.',
      textEn: 'A representative scholarly claim.',
      references: [
        ScholarlyReferenceDetail(
          id: 'reference-1',
          titleAr: 'مَرْجِعٌ تَجْرِيبِيٌّ',
          titleEn: 'Test reference',
          authorAr: 'مُؤَلِّفٌ تَجْرِيبِيٌّ',
          authorEn: 'Test author',
          edition: 'Second edition',
          publisher: 'Test scholarly publisher',
          publicationYear: '2001',
          volume: '2',
          page: '١٢',
          sourceLocator: 'Printed source locator',
          citationDetail: 'Chapter 3, section 2',
          quotationAr: 'اقْتِبَاسٌ عَرَبِيٌّ.',
          quotationEn: 'An English translation of the quotation.',
        ),
      ],
    ),
  ],
  isDevelopmentPreview: false,
);

Future<void> _pumpDetail(
  WidgetTester tester, {
  required double width,
  required double height,
  required double textScale,
  VariantDetail? detail,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        variantDetailProvider(_variantId).overrideWith((ref) async => detail ?? _detail),
      ],
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: const VariantDetailScreen(variantId: _variantId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Variant Detail responsive presentation', () {
    testWidgets('renders scholarly sections at enlarged phone text scale',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 360,
        height: 800,
        textScale: 1.8,
      );

      final scrollable = find.byType(Scrollable).first;
      expect(find.text('Variant and Qur’anic context'), findsOneWidget);
      expect(find.text('مَالِكِ يَوْمِ الدِّينِ'), findsWidgets);
      expect(tester.takeException(), isNull);

      for (final section in [
        'Reading forms',
        'Transmission context',
        'Meaning Insights',
        'References and scholarly evidence',
      ]) {
        await tester.scrollUntilVisible(
          find.text(section),
          300,
          scrollable: scrollable,
        );
        expect(find.text(section), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('exposes scholarly classification and verification labels semantically',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      expect(
        find.bySemanticsLabel('Linguistic Observation'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Unreviewed'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Verification: Unreviewed'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.bySemanticsLabel('Verification: Unreviewed'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps Meaning Insight claims and their sources attached to the insight',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Meaning Insights'),
        300,
        scrollable: scrollable,
      );

      expect(
        find.text('A source-linked tafsir discussion for this insight.'),
        findsOneWidget,
      );
      final sourceTitle = find.text('مَصْدَرٌ تَفْسِيرِيٌّ');
      await tester.scrollUntilVisible(
        sourceTitle,
        300,
        scrollable: scrollable,
      );
      expect(sourceTitle, findsOneWidget);
      final sourceHeader = find.ancestor(
        of: sourceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.ensureVisible(sourceHeader);
      await tester.pumpAndSettle();
      await tester.tap(sourceHeader);
      await tester.pumpAndSettle();
      expect(find.text('Page: ١٠٧'), findsOneWidget);
      expect(find.text('اقْتِبَاسٌ مُرْتَبِطٌ بِالْمُلَاحَظَةِ.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('expands and collapses claim-linked source details', (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();

      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        300,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;

      expect(find.text('Page: ١٢'), findsNothing);
      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      for (final detail in [
        'Edition: Second edition',
        'Publisher: Test scholarly publisher',
        'Year: 2001',
        'Volume: 2',
        'Page: ١٢',
        'Source locator: Printed source locator',
        'Citation: Chapter 3, section 2',
        'اقْتِبَاسٌ عَرَبِيٌّ.',
        'An English translation of the quotation.',
      ]) {
        expect(find.text(detail), findsOneWidget, reason: detail);
      }
      expect(tester.takeException(), isNull);

      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      expect(find.text('Page: ١٢'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sets Variant description direction from its source language',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      final englishDescription = find.text(
        'A representative Variant detail fixture.',
      );
      final englishDescriptionDirectionality = find.ancestor(
        of: englishDescription,
        matching: find.byType(Directionality),
      ).first;
      expect(
        tester.widget<Directionality>(englishDescriptionDirectionality).textDirection,
        TextDirection.ltr,
      );

      final arabicDetail = VariantDetail(
        id: _detail.id,
        variantCode: _detail.variantCode,
        surahNumber: _detail.surahNumber,
        ayahNumber: _detail.ayahNumber,
        ayahTextAr: _detail.ayahTextAr,
        descriptionAr: 'وَصْفٌ عَرَبِيٌّ لِلِاخْتِلَافِ الْقِرَائِيِّ.',
        readings: _detail.readings,
        insights: _detail.insights,
        rules: _detail.rules,
        claims: _detail.claims,
      );
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            variantDetailProvider(_variantId).overrideWith((ref) async => arabicDetail),
          ],
          child: const MaterialApp(
            home: VariantDetailScreen(variantId: _variantId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final arabicDescription = find.text(
        'وَصْفٌ عَرَبِيٌّ لِلِاخْتِلَافِ الْقِرَائِيِّ.',
      );
      final arabicDescriptionDirectionality = find.ancestor(
        of: arabicDescription,
        matching: find.byType(Directionality),
      ).first;
      expect(
        tester.widget<Directionality>(arabicDescriptionDirectionality).textDirection,
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the preferred Arabic scholarly author name right-to-left',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Meaning Insights'),
        300,
        scrollable: scrollable,
      );
      final arabicSourceTitle = find.text('مَصْدَرٌ تَفْسِيرِيٌّ');
      await tester.scrollUntilVisible(
        arabicSourceTitle,
        300,
        scrollable: scrollable,
      );
      final arabicAuthor = tester.widget<Text>(find.text('مُفَسِّرٌ'));
      expect(arabicAuthor.textDirection, TextDirection.rtl);

      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps English Meaning Insight and evidence text left-to-right',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Meaning Insights'),
        300,
        scrollable: scrollable,
      );

      expect(
        tester
            .widget<Text>(find.text('A representative linguistic observation.'))
            .textDirection,
        TextDirection.ltr,
      );
      expect(
        tester
            .widget<Text>(find.text('A source-linked tafsir discussion for this insight.'))
            .textDirection,
        TextDirection.ltr,
      );

      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        300,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.ensureVisible(referenceHeader);
      await tester.pumpAndSettle();
      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      final englishQuotation = find.byWidgetPredicate(
        (widget) =>
            widget is SelectableText &&
            widget.data == 'An English translation of the quotation.',
      );
      expect(tester.widget<SelectableText>(englishQuotation).textDirection,
          TextDirection.ltr);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps reading forms explicitly right-to-left', (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      await tester.scrollUntilVisible(
        find.text('Reading forms'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      for (final reading in [
        'مَالِكِ يَوْمِ الدِّينِ',
        'مَلِكِ يَوْمِ الدِّينِ',
      ]) {
        final readingText = find.text(reading).last;
        final directionality = tester.widget<Directionality>(
          find.ancestor(
            of: readingText,
            matching: find.byType(Directionality),
          ).first,
        );
        expect(directionality.textDirection, TextDirection.rtl);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps Arabic and English transmission names in their own text directions',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      await tester.scrollUntilVisible(
        find.text('Transmission context'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      final transmissionReading = find.text('مَالِكِ يَوْمِ الدِّينِ').last;
      final transmissionDirectionality = tester.widget<Directionality>(
        find.ancestor(
          of: transmissionReading,
          matching: find.byType(Directionality),
        ).first,
      );
      expect(transmissionDirectionality.textDirection, TextDirection.rtl);

      final arabicName = tester.widget<Text>(find.text('نَافِعٌ'));
      final englishName = tester.widget<Text>(find.text('Nafi'));
      final arabicRiwayah = tester.widget<Text>(find.text('وَرْشٌ'));
      final englishRiwayah = tester.widget<Text>(find.text('Warsh'));
      final arabicTariq = tester.widget<Text>(find.text('الْأَزْرَقُ'));
      final englishTariq = tester.widget<Text>(find.text('al-Azraq'));

      expect(arabicName.textDirection, TextDirection.rtl);
      expect(englishName.textDirection, TextDirection.ltr);
      expect(arabicRiwayah.textDirection, TextDirection.rtl);
      expect(englishRiwayah.textDirection, TextDirection.ltr);
      expect(arabicTariq.textDirection, TextDirection.rtl);
      expect(englishTariq.textDirection, TextDirection.ltr);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps Arabic and English Rule text in their own directions',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Related Rules'),
        300,
        scrollable: scrollable,
      );

      final arabicName = tester.widget<Text>(find.text('حُكْمٌ تَجْوِيدِيٌّ'));
      final englishName = tester.widget<Text>(find.text('A recitation rule'));
      final englishDescription =
          tester.widget<Text>(find.text('An English rule description.'));
      final arabicDescription =
          tester.widget<Text>(find.text('وَصْفٌ عَرَبِيٌّ لِلْقَاعِدَةِ.'));

      expect(arabicName.textDirection, TextDirection.rtl);
      expect(englishName.textDirection, TextDirection.ltr);
      expect(englishDescription.textDirection, TextDirection.ltr);
      expect(arabicDescription.textDirection, TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the Qur’anic ayah text explicitly right-to-left', (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      final ayahText = find.text('مَالِكِ يَوْمِ الدِّينِ').first;
      final directionality = tester.widget<Directionality>(
        find.ancestor(
          of: ayahText,
          matching: find.byType(Directionality),
        ).first,
      );

      expect(directionality.textDirection, TextDirection.rtl);
      expect(find.text('سورة الفاتحة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows honest empty states when scholarly detail data is absent',
        (tester) async {
      final emptyDetail = VariantDetail(
        id: _detail.id,
        variantCode: _detail.variantCode,
        surahNumber: _detail.surahNumber,
        ayahNumber: _detail.ayahNumber,
        ayahTextAr: '',
        descriptionEn: null,
        readings: const [],
        insights: const [],
        rules: const [],
        claims: const [],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantDetailProvider(_variantId)
                .overrideWith((ref) async => emptyDetail),
          ],
          child: const MaterialApp(
            home: VariantDetailScreen(variantId: _variantId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Ayah text is not available in the current dataset.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'No reading forms are recorded for this Variant in the current dataset.',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'No transmission associations are recorded for this Variant',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('No documented Meaning Insight is available'),
        findsOneWidget,
      );
      expect(
        find.text('No related Rule is recorded for this Variant in the current dataset.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'No additional scholarly claims are recorded outside the Meaning Insight sections.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('treats whitespace-only reference metadata as unavailable',
        (tester) async {
      final blankReferenceDetail = VariantDetail(
        id: _detail.id,
        variantCode: _detail.variantCode,
        surahNumber: _detail.surahNumber,
        ayahNumber: _detail.ayahNumber,
        ayahTextAr: _detail.ayahTextAr,
        readings: const [],
        insights: const [],
        rules: const [],
        claims: const [
          ScholarlyClaimDetail(
            id: 'blank-metadata-claim',
            claimType: 'reading_attribution',
            subjectId: 'reading-1',
            subjectLabel: 'Reading form',
            verificationStatus: 'unreviewed',
            textEn: 'A claim with incomplete bibliographic metadata.',
            references: [
              ScholarlyReferenceDetail(
                id: 'blank-metadata-reference',
                titleAr: '   ',
                titleEn: ' ',
                authorAr: ' ',
                authorEn: '   ',
                edition: ' ',
                publisher: '   ',
                publicationYear: ' ',
                volume: ' ',
                page: '   ',
                sourceLocator: ' ',
                citationDetail: '   ',
                quotationAr: ' ',
                quotationEn: '   ',
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantDetailProvider(_variantId)
                .overrideWith((ref) async => blankReferenceDetail),
          ],
          child: const MaterialApp(
            home: VariantDetailScreen(variantId: _variantId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('Untitled reference');
      await tester.scrollUntilVisible(
        referenceTitle,
        300,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Additional bibliographic details are not available in the current dataset.',
        ),
        findsOneWidget,
      );
      for (final unavailableField in [
        'Edition:',
        'Publisher:',
        'Year:',
        'Volume:',
        'Page:',
        'Source locator:',
        'Citation:',
        'Original quotation',
        'Translation / note',
      ]) {
        expect(find.textContaining(unavailableField), findsNothing);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps expanded scholarly references readable on a narrow phone',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 360,
        height: 800,
        textScale: 1.8,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        300,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.ensureVisible(referenceHeader);
      await tester.pumpAndSettle();
      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      for (final detail in [
        'Edition: Second edition',
        'Publisher: Test scholarly publisher',
        'Year: 2001',
        'Volume: 2',
        'Page: ١٢',
        'Source locator: Printed source locator',
        'Citation: Chapter 3, section 2',
        'اقْتِبَاسٌ عَرَبِيٌّ.',
        'An English translation of the quotation.',
      ]) {
        await tester.scrollUntilVisible(
          find.text(detail),
          180,
          scrollable: scrollable,
        );
        expect(find.text(detail), findsOneWidget, reason: detail);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps scholarly reference expansion target at least 48 pixels high',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 360,
        height: 800,
        textScale: 1.8,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        300,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.ensureVisible(referenceHeader);
      await tester.pumpAndSettle();

      final targetSize = tester.getSize(referenceHeader);
      expect(targetSize.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });

    testWidgets('announces scholarly reference expansion state to assistive technology',
        (tester) async {
      final semantics = tester.ensureSemantics();

      await _pumpDetail(
        tester,
        width: 360,
        height: 800,
        textScale: 1.0,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        300,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      final expansionSemantics = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'مَرْجِعٌ تَجْرِيبِيٌّ' &&
            widget.properties.expanded != null,
      );
      await tester.ensureVisible(referenceHeader);
      await tester.pumpAndSettle();

      expect(expansionSemantics, findsOneWidget);
      expect(
        tester.getSemantics(expansionSemantics).flagsCollection.isExpanded.toString(),
        'Tristate.isFalse',
      );

      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(expansionSemantics).flagsCollection.isExpanded.toString(),
        'Tristate.isTrue',
      );

      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(expansionSemantics).flagsCollection.isExpanded.toString(),
        'Tristate.isFalse',
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('keeps the reading flow usable on a 320-pixel phone',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 320,
        height: 720,
        textScale: 1.8,
      );

      expect(find.text('Variant and Qur’anic context'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Reading forms'),
        240,
        scrollable: scrollable,
      );
      expect(find.text('مَلِكِ يَوْمِ الدِّينِ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('constrains the scholarly reading column on wide tablets',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 1200,
        height: 900,
        textScale: 1.0,
      );

      final readingColumn = tester.getSize(find.byType(ListView).first);
      expect(readingColumn.width, lessThanOrEqualTo(820));
      expect(readingColumn.width, greaterThan(700));
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the scholarly reading flow usable in phone landscape',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 360,
        textScale: 1.3,
      );

      final scrollable = find.byType(Scrollable).first;
      expect(find.text('Variant and Qur’anic context'), findsOneWidget);
      expect(find.text('مَالِكِ يَوْمِ الدِّينِ'), findsWidgets);
      expect(tester.takeException(), isNull);

      for (final section in [
        'Reading forms',
        'Transmission context',
        'Meaning Insights',
        'References and scholarly evidence',
      ]) {
        await tester.scrollUntilVisible(
          find.text(section),
          220,
          scrollable: scrollable,
        );
        expect(find.text(section), findsOneWidget, reason: section);
        expect(tester.takeException(), isNull);
      }

      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        220,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.ensureVisible(referenceHeader);
      await tester.pumpAndSettle();
      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('An English translation of the quotation.'),
        180,
        scrollable: scrollable,
      );
      expect(find.text('An English translation of the quotation.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the reading flow usable on a compact landscape phone',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 640,
        height: 360,
        textScale: 1.5,
      );

      final scrollable = find.byType(Scrollable).first;
      expect(find.text('Variant and Qur’anic context'), findsOneWidget);
      expect(tester.takeException(), isNull);

      for (final section in [
        'Reading forms',
        'Transmission context',
        'Meaning Insights',
        'References and scholarly evidence',
      ]) {
        await tester.scrollUntilVisible(
          find.text(section),
          180,
          scrollable: scrollable,
        );
        expect(find.text(section), findsOneWidget, reason: section);
        expect(tester.takeException(), isNull);
      }

      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        180,
        scrollable: scrollable,
      );
      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.ensureVisible(referenceHeader);
      await tester.pumpAndSettle();
      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('An English translation of the quotation.'),
        160,
        scrollable: scrollable,
      );
      expect(find.text('An English translation of the quotation.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('allows selecting original Arabic quotations and their translation', (tester) async {
      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      // Follow the same section-by-section navigation used by the passing
      // reference expansion tests, so the target is built before interaction.
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        300,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        300,
        scrollable: scrollable,
      );
      expect(referenceTitle, findsOneWidget);

      final referenceHeader = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ListTile),
      ).first;
      // scrollUntilVisible can stop once the lazily built ListTile exists,
      // even when its render box is still below the viewport. Use the same
      // ensureVisible approach as the passing reference-expansion test above.
      await tester.ensureVisible(referenceHeader);
      await tester.pumpAndSettle();
      final headerRect = tester.getRect(referenceHeader);
      expect(
        headerRect.center.dy,
        inInclusiveRange(0.0, tester.view.physicalSize.height /
            tester.view.devicePixelRatio),
        reason: 'The reference expansion target must be inside the viewport.',
      );
      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

      final arabicQuotation = find.byWidgetPredicate(
        (widget) =>
            widget is SelectableText &&
            widget.data == 'اقْتِبَاسٌ عَرَبِيٌّ.',
      );
      final englishQuotation = find.byWidgetPredicate(
        (widget) =>
            widget is SelectableText &&
            widget.data == 'An English translation of the quotation.',
      );
      expect(arabicQuotation, findsOneWidget);
      expect(englishQuotation, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('copies the recorded bibliographic details of a reference',
        (tester) async {
      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        250,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('مَرْجِعٌ تَجْرِيبِيٌّ');
      await tester.scrollUntilVisible(
        referenceTitle,
        250,
        scrollable: scrollable,
      );
      final referenceTile = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ExpansionTile),
      ).first;
      final copyButton = find.descendant(
        of: referenceTile,
        matching: find.byTooltip('Copy reference details'),
      );
      await tester.scrollUntilVisible(
        copyButton,
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();

      final copyButtonSize = tester.getSize(copyButton);
      expect(copyButtonSize.width, greaterThanOrEqualTo(48));
      expect(copyButtonSize.height, greaterThanOrEqualTo(48));
      expect(find.text('Page: ١٢'), findsNothing);

      await tester.tap(copyButton);
      await tester.pumpAndSettle();

      expect(
        copiedText,
        'مَرْجِعٌ تَجْرِيبِيٌّ\n'
        'Author: مُؤَلِّفٌ تَجْرِيبِيٌّ\n'
        'Edition: Second edition\n'
        'Publisher: Test scholarly publisher\n'
        'Year: 2001\n'
        'Volume: 2\n'
        'Page: ١٢\n'
        'Source locator: Printed source locator\n'
        'Citation: Chapter 3, section 2\n'
        'Original quotation: اقْتِبَاسٌ عَرَبِيٌّ.\n'
        'Translation / note: An English translation of the quotation.',
      );
      expect(copiedText, isNot(contains('Test author')));
      expect(find.text('Reference details copied'), findsOneWidget);
      expect(find.text('Page: ١٢'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders without layout exceptions at tablet width',
        (tester) async {
      await _pumpDetail(
        tester,
        width: 1200,
        height: 900,
        textScale: 1.0,
      );

      expect(find.text('Variant and Qur’anic context'), findsOneWidget);
      expect(find.text('Reading forms'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets('copies English author fallback and omits blank reference metadata',
        (tester) async {
      const fallbackDetail = VariantDetail(
        id: _variantId,
        variantCode: 'al-fatihah-1-4',
        surahNumber: 1,
        ayahNumber: 4,
        ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
        readings: [],
        insights: [],
        rules: [],
        claims: [
          ScholarlyClaimDetail(
            id: 'fallback-claim',
            claimType: 'reading_attribution',
            subjectId: 'fallback-reading',
            subjectLabel: 'Reading form',
            verificationStatus: 'unreviewed',
            references: [
              ScholarlyReferenceDetail(
                id: 'fallback-reference',
                titleEn: 'English reference title',
                authorEn: 'English author',
                edition: '   ',
                publisher: '',
                publicationYear: null,
                volume: ' ',
                page: null,
                sourceLocator: '   ',
                citationDetail: 'Chapter 1',
                quotationAr: '   ',
                quotationEn: ' ',
              ),
            ],
          ),
        ],
      );

      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await _pumpDetail(
        tester,
        width: 800,
        height: 1000,
        textScale: 1.0,
        detail: fallbackDetail,
      );

      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('References and scholarly evidence'),
        250,
        scrollable: scrollable,
      );
      final referenceTitle = find.text('English reference title');
      await tester.scrollUntilVisible(
        referenceTitle,
        250,
        scrollable: scrollable,
      );
      final referenceTile = find.ancestor(
        of: referenceTitle,
        matching: find.byType(ExpansionTile),
      ).first;
      final copyButton = find.descendant(
        of: referenceTile,
        matching: find.byTooltip('Copy reference details'),
      );
      await tester.tap(copyButton);
      await tester.pumpAndSettle();

      expect(
        copiedText,
        'English reference title\n'
        'Author: English author\n'
        'Citation: Chapter 1',
      );
      expect(copiedText, isNot(contains('Edition:')));
      expect(copiedText, isNot(contains('Publisher:')));
      expect(copiedText, isNot(contains('Source locator:')));
      expect(copiedText, isNot(contains('Original quotation:')));
      expect(copiedText, isNot(contains('Translation / note:')));
      expect(find.text('Reference details copied'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

  });
}
