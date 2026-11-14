import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/database/app_database.dart';
import '../../explorer/data/variant_explorer_repository.dart';
import 'development_variant_detail_preview.dart';

final variantDetailRepositoryProvider = Provider<VariantDetailRepository>((ref) {
  return VariantDetailRepository(ref.watch(appDatabaseProvider));
});

final variantDetailProvider =
    FutureProvider.family<VariantDetail, String>((ref, variantId) async {
  final repository = ref.watch(variantDetailRepositoryProvider);
  final stored = await repository.load(variantId);
  if (stored != null) return stored;

  final explorerItems = await ref.watch(variantExplorerItemsProvider.future);
  for (final item in explorerItems) {
    if (item.id == variantId) return buildDevelopmentVariantDetailPreview(item);
  }
  throw StateError('Variant $variantId is not available in the current dataset.');
});

class VariantDetailRepository {
  const VariantDetailRepository(this._database);

  final AppDatabase _database;

  Future<VariantDetail?> load(String variantId) async {
    final variantRows = await _database.customSelect(
      'SELECT v.id, v.ayah_id, v.variant_code, v.description_ar, v.description_en, '
      'a.surah_number, a.ayah_number, a.arabic_text '
      'FROM variants v INNER JOIN ayahs a ON a.id = v.ayah_id '
      'WHERE v.id = ?',
      variables: [Variable.withString(variantId)],
    ).get();
    if (variantRows.isEmpty) return null;
    final variant = variantRows.first;

    final readingRows = await _database.customSelect(
      'SELECT id, reading_text_ar, description FROM variant_readings '
      'WHERE variant_id = ? ORDER BY created_at, id',
      variables: [Variable.withString(variantId)],
    ).get();
    final readingIds = readingRows.map((row) => row.read<String>('id')).toList();

    final transmissionByReading = <String, List<TransmissionDetail>>{};
    if (readingIds.isNotEmpty) {
      final placeholders = List.filled(readingIds.length, '?').join(', ');
      final rows = await _database.customSelect(
        'SELECT ta.id AS association_id, ta.variant_reading_id, '
        'q.name_ar AS qari_name_ar, q.name_en AS qari_name_en, '
        'r.name_ar AS riwayah_name_ar, r.name_en AS riwayah_name_en, '
        't.name_ar AS tariq_name_ar, t.name_en AS tariq_name_en '
        'FROM transmission_associations ta '
        'INNER JOIN turuq t ON t.id = ta.tariq_id '
        'INNER JOIN riwayat r ON r.id = t.riwayah_id '
        'INNER JOIN qaris q ON q.id = r.qari_id '
        'WHERE ta.variant_reading_id IN ($placeholders) '
        'ORDER BY q.canonical_order, r.name_ar, t.name_ar',
        variables: readingIds.map(Variable.withString).toList(),
      ).get();
      for (final row in rows) {
        transmissionByReading
            .putIfAbsent(row.read<String>('variant_reading_id'), () => [])
            .add(TransmissionDetail(
              associationId: row.read<String>('association_id'),
              qariNameAr: row.read<String>('qari_name_ar'),
              qariNameEn: row.read<String?>('qari_name_en'),
              riwayahNameAr: row.read<String>('riwayah_name_ar'),
              riwayahNameEn: row.read<String?>('riwayah_name_en'),
              tariqNameAr: row.read<String>('tariq_name_ar'),
              tariqNameEn: row.read<String?>('tariq_name_en'),
            ));
      }
    }

    final readings = [
      for (final row in readingRows)
        VariantReadingDetail(
          id: row.read<String>('id'),
          textAr: row.read<String>('reading_text_ar'),
          description: row.read<String?>('description'),
          transmissions: List.unmodifiable(
            transmissionByReading[row.read<String>('id')] ?? const [],
          ),
        ),
    ];

    final insightRows = await _database.customSelect(
      'SELECT id, insight_type, explanation_ar, explanation_en, '
      'interpretation_status FROM meaning_insights '
      'WHERE variant_id = ? ORDER BY created_at, id',
      variables: [Variable.withString(variantId)],
    ).get();
    final insightIds = insightRows.map((row) => row.read<String>('id')).toList();

    final ruleRows = await _database.customSelect(
      'SELECT r.id, r.name_ar, r.name_en, r.description_ar, r.description_en '
      'FROM variant_rules vr INNER JOIN rules r ON r.id = vr.rule_id '
      'WHERE vr.variant_id = ? ORDER BY r.name_ar',
      variables: [Variable.withString(variantId)],
    ).get();
    final ruleIds = ruleRows.map((row) => row.read<String>('id')).toList();

    final transmissionIds = transmissionByReading.values
        .expand((associations) => associations)
        .map((association) => association.associationId)
        .toList();

    final claimConditions = <String>[
      'sc.variant_id = ?',
      'sc.ayah_id = ?',
      if (readingIds.isNotEmpty)
        'sc.variant_reading_id IN (${List.filled(readingIds.length, '?').join(', ')})',
      if (insightIds.isNotEmpty)
        'sc.meaning_insight_id IN (${List.filled(insightIds.length, '?').join(', ')})',
      if (ruleIds.isNotEmpty)
        'sc.rule_id IN (${List.filled(ruleIds.length, '?').join(', ')})',
      if (transmissionIds.isNotEmpty)
        'sc.transmission_association_id IN (${List.filled(transmissionIds.length, '?').join(', ')})',
      'sc.qari_id IN (SELECT DISTINCT q.id FROM qaris q '
          'INNER JOIN riwayat r ON r.qari_id = q.id '
          'INNER JOIN turuq t ON t.riwayah_id = r.id '
          'INNER JOIN transmission_associations ta ON ta.tariq_id = t.id '
          'INNER JOIN variant_readings vr ON vr.id = ta.variant_reading_id '
          'WHERE vr.variant_id = ?)',
    ];
    final claimVariables = <Variable>[
      Variable.withString(variantId),
      Variable.withString(variant.read<String>('ayah_id')),
    ];
    claimVariables.addAll(readingIds.map(Variable.withString));
    claimVariables.addAll(insightIds.map(Variable.withString));
    claimVariables.addAll(ruleIds.map(Variable.withString));
    claimVariables.addAll(transmissionIds.map(Variable.withString));
    claimVariables.add(Variable.withString(variantId));

    final claimRows = await _database.customSelect(
      'SELECT sc.id, sc.claim_type, sc.claim_text_ar, sc.claim_text_en, '
      'sc.verification_status, '
      'CASE WHEN sc.variant_id IS NOT NULL THEN sc.variant_id '
      'WHEN sc.ayah_id IS NOT NULL THEN sc.ayah_id '
      'WHEN sc.variant_reading_id IS NOT NULL THEN sc.variant_reading_id '
      'WHEN sc.transmission_association_id IS NOT NULL THEN sc.transmission_association_id '
      'WHEN sc.meaning_insight_id IS NOT NULL THEN sc.meaning_insight_id '
      'WHEN sc.rule_id IS NOT NULL THEN sc.rule_id '
      'WHEN sc.qari_id IS NOT NULL THEN sc.qari_id END AS subject_id, '
      'CASE WHEN sc.variant_id IS NOT NULL THEN \'Variant\' '
      'WHEN sc.ayah_id IS NOT NULL THEN \'Ayah\' '
      'WHEN sc.variant_reading_id IS NOT NULL THEN \'Reading form\' '
      'WHEN sc.transmission_association_id IS NOT NULL THEN \'Transmission\' '
      'WHEN sc.meaning_insight_id IS NOT NULL THEN \'Meaning Insight\' '
      'WHEN sc.rule_id IS NOT NULL THEN \'Rule\' '
      'WHEN sc.qari_id IS NOT NULL THEN \'Qāriʾ\' ELSE \'Scholarly claim\' END AS subject_label '
      'FROM scholarly_claims sc WHERE ${claimConditions.join(' OR ')} '
      'ORDER BY sc.created_at, sc.id',
      variables: claimVariables,
    ).get();

    final claims = <ScholarlyClaimDetail>[];
    for (final claim in claimRows) {
      final claimId = claim.read<String>('id');
      final referenceRows = await _database.customSelect(
        'SELECT ref.id, ref.title_ar, ref.title_en, ref.author_ar, ref.author_en, '
        'ref.edition, ref.publisher, ref.publication_year, ref.volume, ref.page, '
        'ref.source_locator, cr.citation_detail, cr.quotation_ar, cr.quotation_en '
        'FROM claim_references cr INNER JOIN "references" ref ON ref.id = cr.reference_id '
        'WHERE cr.claim_id = ? ORDER BY ref.title_ar, ref.title_en',
        variables: [Variable.withString(claimId)],
      ).get();
      claims.add(ScholarlyClaimDetail(
        id: claimId,
        claimType: claim.read<String>('claim_type'),
        subjectId: claim.read<String>('subject_id'),
        subjectLabel: claim.read<String>('subject_label'),
        textAr: claim.read<String?>('claim_text_ar'),
        textEn: claim.read<String?>('claim_text_en'),
        verificationStatus: claim.read<String>('verification_status'),
        references: [
          for (final row in referenceRows)
            ScholarlyReferenceDetail(
              id: row.read<String>('id'),
              titleAr: row.read<String?>('title_ar'),
              titleEn: row.read<String?>('title_en'),
              authorAr: row.read<String?>('author_ar'),
              authorEn: row.read<String?>('author_en'),
              edition: row.read<String?>('edition'),
              publisher: row.read<String?>('publisher'),
              publicationYear: row.read<String?>('publication_year'),
              volume: row.read<String?>('volume'),
              page: row.read<String?>('page'),
              sourceLocator: row.read<String?>('source_locator'),
              citationDetail: row.read<String?>('citation_detail'),
              quotationAr: row.read<String?>('quotation_ar'),
              quotationEn: row.read<String?>('quotation_en'),
            ),
        ],
      ));
    }

    return VariantDetail(
      id: variant.read<String>('id'),
      variantCode: variant.read<String>('variant_code'),
      surahNumber: variant.read<int>('surah_number'),
      ayahNumber: variant.read<int>('ayah_number'),
      ayahTextAr: variant.read<String>('arabic_text'),
      descriptionAr: variant.read<String?>('description_ar'),
      descriptionEn: variant.read<String?>('description_en'),
      readings: readings,
      insights: [
        for (final row in insightRows)
          MeaningInsightDetail(
            id: row.read<String>('id'),
            type: row.read<String>('insight_type'),
            explanationAr: row.read<String?>('explanation_ar'),
            explanationEn: row.read<String?>('explanation_en'),
            interpretationStatus: row.read<String>('interpretation_status'),
            claims: claims
                .where((claim) =>
                    claim.subjectLabel == 'Meaning Insight' &&
                    claim.subjectId == row.read<String>('id'))
                .toList(growable: false),
          ),
      ],
      rules: [
        for (final row in ruleRows)
          RuleDetail(
            id: row.read<String>('id'),
            nameAr: row.read<String>('name_ar'),
            nameEn: row.read<String?>('name_en'),
            descriptionAr: row.read<String?>('description_ar'),
            descriptionEn: row.read<String?>('description_en'),
          ),
      ],
      claims: claims,
      isDevelopmentPreview: false,
    );
  }
}

class VariantDetail {
  const VariantDetail({
    required this.id,
    required this.variantCode,
    required this.surahNumber,
    required this.ayahNumber,
    required this.ayahTextAr,
    required this.readings,
    required this.insights,
    required this.rules,
    required this.claims,
    this.descriptionAr,
    this.descriptionEn,
    this.isDevelopmentPreview = false,
    this.previewSourceCitation,
    this.previewSourceUrl,
  });

  final String id;
  final String variantCode;
  final int surahNumber;
  final int ayahNumber;
  final String ayahTextAr;
  final String? descriptionAr;
  final String? descriptionEn;
  final List<VariantReadingDetail> readings;
  final List<MeaningInsightDetail> insights;
  final List<RuleDetail> rules;
  final List<ScholarlyClaimDetail> claims;
  final bool isDevelopmentPreview;
  final String? previewSourceCitation;
  final String? previewSourceUrl;

  factory VariantDetail.fromExplorerItem(VariantExplorerItem item) =>
      VariantDetail(
        id: item.id,
        variantCode: item.variantCode,
        surahNumber: item.surahNumber,
        ayahNumber: item.ayahNumber,
        ayahTextAr: item.readingForms.isNotEmpty
            ? item.readingForms.first
            : '',
        descriptionAr: item.descriptionAr,
        descriptionEn: item.descriptionEn,
        readings: [
          for (var index = 0; index < item.readingForms.length; index++)
            VariantReadingDetail(
              id: 'preview-reading-$index',
              textAr: item.readingForms[index],
              transmissions: const [],
            ),
        ],
        insights: const [],
        rules: const [],
        claims: const [],
        isDevelopmentPreview: item.isDevelopmentPreview,
        previewSourceCitation: item.sourceCitation,
        previewSourceUrl: item.sourceUrl,
      );
}

class VariantReadingDetail {
  const VariantReadingDetail({
    required this.id,
    required this.textAr,
    required this.transmissions,
    this.description,
  });
  final String id;
  final String textAr;
  final String? description;
  final List<TransmissionDetail> transmissions;
}

class TransmissionDetail {
  const TransmissionDetail({
    required this.associationId,
    required this.qariNameAr,
    required this.riwayahNameAr,
    required this.tariqNameAr,
    this.qariNameEn,
    this.riwayahNameEn,
    this.tariqNameEn,
  });
  final String associationId;
  final String qariNameAr;
  final String? qariNameEn;
  final String riwayahNameAr;
  final String? riwayahNameEn;
  final String tariqNameAr;
  final String? tariqNameEn;
}

class MeaningInsightDetail {
  const MeaningInsightDetail({
    required this.id,
    required this.type,
    required this.interpretationStatus,
    required this.claims,
    this.explanationAr,
    this.explanationEn,
  });
  final String id;
  final String type;
  final String interpretationStatus;
  final String? explanationAr;
  final String? explanationEn;
  final List<ScholarlyClaimDetail> claims;

  bool get isAiGenerated {
    final normalized = '${type.toLowerCase()} ${interpretationStatus.toLowerCase()}';
    return normalized.contains('ai_generated') ||
        normalized.contains('ai-generated');
  }
}

class RuleDetail {
  const RuleDetail({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
  });
  final String id;
  final String nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
}

class ScholarlyClaimDetail {
  const ScholarlyClaimDetail({
    required this.id,
    required this.claimType,
    required this.subjectId,
    required this.subjectLabel,
    required this.verificationStatus,
    required this.references,
    this.textAr,
    this.textEn,
  });
  final String id;
  final String claimType;
  final String subjectId;
  final String subjectLabel;
  final String verificationStatus;
  final String? textAr;
  final String? textEn;
  final List<ScholarlyReferenceDetail> references;
}

class ScholarlyReferenceDetail {
  const ScholarlyReferenceDetail({
    required this.id,
    this.titleAr,
    this.titleEn,
    this.authorAr,
    this.authorEn,
    this.edition,
    this.publisher,
    this.publicationYear,
    this.volume,
    this.page,
    this.sourceLocator,
    this.citationDetail,
    this.quotationAr,
    this.quotationEn,
  });
  final String id;
  final String? titleAr;
  final String? titleEn;
  final String? authorAr;
  final String? authorEn;
  final String? edition;
  final String? publisher;
  final String? publicationYear;
  final String? volume;
  final String? page;
  final String? sourceLocator;
  final String? citationDetail;
  final String? quotationAr;
  final String? quotationEn;
}
