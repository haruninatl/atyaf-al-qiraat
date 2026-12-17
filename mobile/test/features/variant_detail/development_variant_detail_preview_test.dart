import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';

void main() {
  group('development Variant Detail previews', () {
    test('generic preview mapping never presents a reading fragment as the full Ayah', () {
      const item = VariantExplorerItem(
        id: 'preview-unmapped-variant',
        variantCode: 'PREVIEW-TEST',
        surahNumber: 2,
        ayahNumber: 9,
        readingForms: ['يَخْدَعُونَ', 'يُخَادِعُونَ'],
        hasMeaningInsights: false,
        isDevelopmentPreview: true,
      );

      final detail = VariantDetail.fromExplorerItem(item);

      expect(detail.ayahTextAr, isEmpty);
      expect(
        detail.readings.map((reading) => reading.textAr),
        ['يَخْدَعُونَ', 'يُخَادِعُونَ'],
      );
    });
    const expectedReadingForms = <String, List<String>>{
      'preview-al-fatihah-1-4-malik': [
        'مَلِكِ يَوْمِ الدِّينِ',
        'مَالِكِ يَوْمِ الدِّينِ',
      ],
      'preview-al-fatihah-1-6-sirat': [
        'الصِّرَاطَ الْمُسْتَقِيمَ',
        'السِّرَاطَ الْمُسْتَقِيمَ',
      ],
      'preview-al-baqarah-2-259-nunshiru': [
        'كَيْفَ نُنْشِرُهَا',
        'كَيْفَ نُنْشِزُهَا',
      ],
      'preview-al-baqarah-2-222-yathurna': [
        'حَتَّىٰ يَطْهُرْنَ',
        'حَتَّىٰ يَطَّهَّرْنَ',
      ],
      'preview-al-imran-3-146-qatala': [
        'قَاتَلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ',
        'قُتِلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ',
      ],
      'preview-al-baqarah-2-125-ittakhidhu': [
        'وَاتَّخِذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
        'وَاتَّخَذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
      ],
      'preview-al-baqarah-2-285-kutub': [
        'وَكُتُبِهِ',
        'وَكِتَابِهِ',
      ],
      'preview-al-baqarah-2-184-miskin': [
        'فِدْيَةُ طَعَامِ مَسَاكِينَ',
        'فِدْيَةٌ طَعَامُ مَسَاكِينَ',
        'فِدْيَةٌ طَعَامُ مِسْكِينٍ',
      ],
      'preview-al-baqarah-2-132-awsa': [
        'وَأَوْصَىٰ',
        'وَوَصَّىٰ',
      ],
      'preview-an-nisa-4-43-lamastum': [
        'أَوْ لَامَسْتُمُ النِّسَاءَ',
        'أَوْ لَمَسْتُمُ النِّسَاءَ',
      ],
      'preview-al-baqarah-2-9-yakhdaun': [
        'وَمَا يَخْدَعُونَ إِلَّا أَنْفُسَهُمْ',
        'وَمَا يُخَادِعُونَ إِلَّا أَنْفُسَهُمْ',
      ],
      'preview-an-nisa-4-94-fatabayyanu': [
        'فَتَبَيَّنُوا',
        'فَتَثَبَّتُوا',
      ],
    };

    test('every Explorer preview has a matching, source-traceable Detail model', () {
      expect(
        developmentVariantPreviewItems.map((item) => item.id).toSet(),
        expectedReadingForms.keys.toSet(),
      );

      for (final item in developmentVariantPreviewItems) {
        final detail = buildDevelopmentVariantDetailPreview(item);

        expect(detail.id, item.id, reason: item.id);
        expect(detail.isDevelopmentPreview, isTrue, reason: item.id);
        expect(detail.readings.map((reading) => reading.textAr),
            containsAll(expectedReadingForms[item.id]!), reason: item.id);
        expect(detail.readings, isNotEmpty, reason: item.id);
        expect(detail.insights, isNotEmpty, reason: item.id);
        expect(detail.claims, isNotEmpty, reason: item.id);
      }
    });

    test('scholarly claims retain their evidence and provisional status', () {
      for (final item in developmentVariantPreviewItems) {
        final detail = buildDevelopmentVariantDetailPreview(item);

        for (final claim in detail.claims) {
          expect(
            claim.verificationStatus,
            'unreviewed',
            reason: '${item.id}: ${claim.id}',
          );
          expect(
            claim.references,
            isNotEmpty,
            reason: '${item.id}: ${claim.id} must retain its source',
          );
          for (final reference in claim.references) {
            expect(reference.sourceLocator, isNotNull,
                reason: '${item.id}: ${reference.id}');
          }
        }
      }
    });

    test('Al-Baqarah 2:184 does not attach a combined form to all tanwin readers', () {
      final item = developmentVariantPreviewItems.firstWhere(
        (candidate) => candidate.id == 'preview-al-baqarah-2-184-miskin',
      );
      final detail = buildDevelopmentVariantDetailPreview(item);

      expect(
        detail.claims.any(
          (claim) => claim.subjectId == 'preview-reading-baqarah-184-tanwin',
        ),
        isFalse,
      );
      expect(
        detail.readings[1].description,
        contains('without adding a new transmitter attribution'),
      );
    });

    test('Meaning Insight claims remain linked to their own insight subjects', () {
      for (final item in developmentVariantPreviewItems) {
        final detail = buildDevelopmentVariantDetailPreview(item);

        for (final insight in detail.insights) {
          expect(insight.interpretationStatus, 'unreviewed', reason: item.id);
          expect(insight.claims, isNotEmpty, reason: item.id);

          for (final claim in insight.claims) {
            expect(claim.subjectLabel, 'Meaning Insight', reason: claim.id);
            expect(claim.subjectId, insight.id, reason: claim.id);
            expect(
              detail.claims.any((detailClaim) => detailClaim.id == claim.id),
              isTrue,
              reason: '${item.id}: insight claim must also be in the full claim set',
            );
          }
        }
      }
    });

    test('phonetic and morphological observations are not mislabeled as tafsir implications', () {
      final sirat = buildDevelopmentVariantDetailPreview(
        developmentVariantPreviewItems.firstWhere(
          (item) => item.id == 'preview-al-fatihah-1-6-sirat',
        ),
      );
      final awsa = buildDevelopmentVariantDetailPreview(
        developmentVariantPreviewItems.firstWhere(
          (item) => item.id == 'preview-al-baqarah-2-132-awsa',
        ),
      );

      expect(sirat.insights.single.type, 'linguistic_observation');
      expect(awsa.insights.single.type, 'linguistic_observation');
    });

    test('Al-Nisa 4:43 keeps morphological contrast separate from the wider tafsir debate', () {
      final item = developmentVariantPreviewItems.firstWhere(
        (candidate) => candidate.id == 'preview-an-nisa-4-43-lamastum',
      );
      final detail = buildDevelopmentVariantDetailPreview(item);

      expect(detail.insights.single.type, 'linguistic_observation');
      expect(detail.insights.single.explanationEn,
          contains('close in meaning'));
      expect(detail.insights.single.explanationEn,
          contains('wider tafsir debate'));
      expect(detail.claims.map((claim) => claim.claimType),
          contains('reading_attribution'));
      expect(detail.claims.map((claim) => claim.claimType),
          contains('tafsir_discussion'));
      expect(detail.readings.map((reading) => reading.textAr), containsAll([
        'أَوْ لَامَسْتُمُ النِّسَاءَ',
        'أَوْ لَمَسْتُمُ النِّسَاءَ',
      ]));
    });

    test('Al-Nisa 4:94 preserves al-Tabari’s explicit convergence of meaning', () {
      final item = developmentVariantPreviewItems.firstWhere(
        (candidate) => candidate.id == 'preview-an-nisa-4-94-fatabayyanu',
      );
      final detail = buildDevelopmentVariantDetailPreview(item);

      expect(detail.insights.single.type, 'linguistic_observation');
      expect(detail.insights.single.explanationEn,
          contains('one meaning, though their wording differs'));
      expect(detail.claims.map((claim) => claim.claimType),
          contains('tafsir_discussion'));
      expect(detail.readings.map((reading) => reading.textAr),
          containsAll(['فَتَبَيَّنُوا', 'فَتَثَبَّتُوا']));
    });

    test('Al-Fatihah 1:4 does not infer locus-level routes from general transmission registers', () {
      final item = developmentVariantPreviewItems.firstWhere(
        (candidate) => candidate.id == 'preview-al-fatihah-1-4-malik',
      );
      final detail = buildDevelopmentVariantDetailPreview(item);
      final malikReading = detail.readings.firstWhere(
        (reading) => reading.id == 'preview-reading-malik',
      );

      expect(malikReading.transmissions, isEmpty);
      expect(
        detail.claims.map((claim) => claim.claimType),
        isNot(contains('transmission_route')),
      );
      expect(
        detail.claims.map((claim) => claim.id),
        isNot(contains('preview-claim-qalun-abu-nashit-route')),
      );
    });

    test('Al-Baqarah 2:9 distinguishes al-Tabari’s preference from canonical attribution', () {
      final item = developmentVariantPreviewItems.firstWhere(
        (candidate) => candidate.id == 'preview-al-baqarah-2-9-yakhdaun',
      );
      final detail = buildDevelopmentVariantDetailPreview(item);

      expect(detail.insights.single.type, 'tafsir_implication');
      expect(detail.insights.single.interpretationStatus, 'unreviewed');
      expect(detail.insights.single.explanationEn,
          contains('prefers the Form I reading'));
      expect(detail.insights.single.explanationEn,
          contains('not a consensus'));
      expect(detail.claims.map((claim) => claim.claimType),
          contains('reading_attribution'));
      expect(detail.claims.map((claim) => claim.claimType),
          contains('tafsir_discussion'));
      expect(detail.readings.map((reading) => reading.textAr), containsAll([
        'وَمَا يَخْدَعُونَ إِلَّا أَنْفُسَهُمْ',
        'وَمَا يُخَادِعُونَ إِلَّا أَنْفُسَهُمْ',
      ]));
    });

    test('preview claims point to an existing subject of the declared type', () {
      for (final item in developmentVariantPreviewItems) {
        final detail = buildDevelopmentVariantDetailPreview(item);
        final readingIds = detail.readings.map((reading) => reading.id).toSet();
        final transmissionIds = detail.readings
            .expand((reading) => reading.transmissions)
            .map((transmission) => transmission.associationId)
            .toSet();
        final insightIds = detail.insights.map((insight) => insight.id).toSet();
        final ruleIds = detail.rules.map((rule) => rule.id).toSet();

        for (final claim in detail.claims) {
          final subjectExists = switch (claim.subjectLabel) {
            'Variant' => claim.subjectId == detail.id,
            'Reading form' => readingIds.contains(claim.subjectId),
            'Transmission' => transmissionIds.contains(claim.subjectId),
            'Meaning Insight' => insightIds.contains(claim.subjectId),
            'Rule' => ruleIds.contains(claim.subjectId),
            // Ayah and Qāriʾ subjects are external to this detail projection.
            'Ayah' || 'Qāriʾ' => true,
            _ => false,
          };
          expect(
            subjectExists,
            isTrue,
            reason: '${item.id}: ${claim.id} points to missing or mismatched '
                '${claim.subjectLabel} subject ${claim.subjectId}',
          );
        }
      }
    });

  });
}
