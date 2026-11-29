import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'keeps Variant evidence reachable on a narrow landscape phone at enlarged text',
    (tester) async {
      const variantId = 'compact-landscape-evidence';
      final detail = VariantDetail(
        id: variantId,
        variantCode: 'COMPACT-001',
        surahNumber: 1,
        ayahNumber: 4,
        ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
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
        ],
        insights: const [
          MeaningInsightDetail(
            id: 'insight-1',
            type: 'linguistic_observation',
            interpretationStatus: 'unreviewed',
            explanationEn: 'A provisional linguistic observation.',
            claims: [
              ScholarlyClaimDetail(
                id: 'claim-1',
                claimType: 'tafsir_discussion',
                subjectId: variantId,
                subjectLabel: 'Variant',
                verificationStatus: 'unreviewed',
                textEn: 'A provisional source-linked discussion.',
                references: [
                  ScholarlyReferenceDetail(
                    id: 'reference-1',
                    titleAr: 'مَصْدَرٌ تَفْسِيرِيٌّ',
                    titleEn: 'Tafsir source',
                    page: '١٠٧',
                    quotationAr: 'اقْتِبَاسٌ عَرَبِيٌّ.',
                    quotationEn: 'An English translation of the quotation.',
                  ),
                ],
              ),
            ],
          ),
        ],
        rules: const [],
        claims: const [
          ScholarlyClaimDetail(
            id: 'claim-1',
            claimType: 'tafsir_discussion',
            subjectId: variantId,
            subjectLabel: 'Variant',
            verificationStatus: 'unreviewed',
            textEn: 'A provisional source-linked discussion.',
            references: [
              ScholarlyReferenceDetail(
                id: 'reference-1',
                titleAr: 'مَصْدَرٌ تَفْسِيرِيٌّ',
                titleEn: 'Tafsir source',
                page: '١٠٧',
                quotationAr: 'اقْتِبَاسٌ عَرَبِيٌّ.',
                quotationEn: 'An English translation of the quotation.',
              ),
            ],
          ),
        ],
      );

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(640, 360);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantDetailProvider(variantId).overrideWith((ref) async => detail),
          ],
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(1.5),
              ),
              child: child!,
            ),
            home: const VariantDetailScreen(variantId: variantId),
          ),
        ),
      );
      await tester.pumpAndSettle();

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

      final sourceTitle = find.text('مَصْدَرٌ تَفْسِيرِيٌّ');
      expect(sourceTitle, findsOneWidget);
      await tester.ensureVisible(sourceTitle);
      await tester.pumpAndSettle();
      final sourceHeader = find.ancestor(
        of: sourceTitle,
        matching: find.byType(ListTile),
      ).first;
      await tester.ensureVisible(sourceHeader);
      await tester.pumpAndSettle();
      await tester.tap(sourceHeader);
      await tester.pumpAndSettle();

      for (final evidence in [
        'Page: ١٠٧',
        'اقْتِبَاسٌ عَرَبِيٌّ.',
        'An English translation of the quotation.',
      ]) {
        await tester.ensureVisible(find.text(evidence));
        await tester.pumpAndSettle();
        expect(find.text(evidence), findsOneWidget, reason: evidence);
      }
      expect(tester.takeException(), isNull);
    },
  );
}
