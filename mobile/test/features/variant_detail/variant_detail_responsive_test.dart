import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      claims: [],
    ),
  ],
  rules: const [],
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
          authorAr: 'مُؤَلِّفٌ',
          page: '١٢',
          quotationAr: 'اقْتِبَاسٌ عَرَبِيٌّ.',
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
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        variantDetailProvider(_variantId).overrideWith((ref) async => _detail),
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
        find.bySemanticsLabel('linguistic_observation'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('unreviewed'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Verification: unreviewed'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.bySemanticsLabel('Verification: unreviewed'),
        findsOneWidget,
      );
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

      expect(find.text('Page: ١٢'), findsOneWidget);
      expect(find.text('اقْتِبَاسٌ عَرَبِيٌّ.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(referenceHeader);
      await tester.pumpAndSettle();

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
  });
}
