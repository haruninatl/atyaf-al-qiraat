import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/quran/surah_names.dart';
import '../data/variant_detail_repository.dart';

class VariantDetailScreen extends ConsumerWidget {
  const VariantDetailScreen({super.key, required this.variantId});

  final String variantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(variantDetailProvider(variantId));
    return Scaffold(
      appBar: AppBar(title: const Text('Variant Detail')),
      body: SafeArea(
        child: detail.when(
          loading: () => Center(
            child: Semantics(
              liveRegion: true,
              label: 'Loading Variant detail',
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, stackTrace) => _DetailError(
            onRetry: () => ref.invalidate(variantDetailProvider(variantId)),
          ),
          data: (variant) => _DetailContent(detail: variant),
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.detail});

  final VariantDetail detail;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 36),
          children: [
            if (detail.isDevelopmentPreview) ...[
              _DevelopmentNotice(),
              const SizedBox(height: 16),
            ],
            _IdentitySection(detail: detail),
            const SizedBox(height: 18),
            _ReadingFormsSection(readings: detail.readings),
            const SizedBox(height: 18),
            _TransmissionSection(readings: detail.readings),
            const SizedBox(height: 18),
            _MeaningInsightsSection(insights: detail.insights),
            const SizedBox(height: 18),
            _RulesSection(rules: detail.rules),
            const SizedBox(height: 18),
            _EvidenceSection(
              claims: detail.claims
                  .where((claim) => claim.subjectLabel != 'Meaning Insight')
                  .toList(growable: false),
              previewCitation: detail.previewSourceCitation,
              previewUrl: detail.previewSourceUrl,
            ),
          ],
        ),
      ),
    );
  }
}

class _DevelopmentNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        label:
            'Development preview. This example is source-traceable but is not part of an approved production dataset.',
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AtyafColors.accentSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AtyafColors.dividerSubtle),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.science_outlined,
                    color: AtyafColors.textMuted, size: 19),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Development preview — this example is source-traceable but is not part of an approved production dataset.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AtyafColors.textSecondary,
                          height: 1.5,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _IdentitySection extends StatelessWidget {
  const _IdentitySection({required this.detail});

  final VariantDetail detail;

  @override
  Widget build(BuildContext context) => _DetailSection(
        title: 'Variant and Qur’anic context',
        subtitle: 'Surah ${detail.surahNumber} · Ayah ${detail.ayahNumber}',
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: 'Variant ${detail.variantCode}, Surah ${detail.surahNumber}, Ayah ${detail.ayahNumber}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  'سورة ${arabicSurahNameForNumber(detail.surahNumber) ?? detail.surahNumber}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AtyafColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            if (detail.ayahTextAr.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 20),
                decoration: BoxDecoration(
                  color: AtyafColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    detail.ayahTextAr,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontSize: 27,
                          height: 1.9,
                          color: AtyafColors.textPrimary,
                        ),
                  ),
                ),
              )
            else
              const _SectionEmpty(
                message: 'Ayah text is not available in the current dataset.',
              ),
            if (detail.descriptionAr?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 14),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  detail.descriptionAr!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AtyafColors.textPrimary,
                        height: 1.8,
                      ),
                ),
              ),
            ],
            if (detail.descriptionEn?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  detail.descriptionEn!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AtyafColors.textSecondary,
                        height: 1.6,
                      ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                detail.variantCode,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AtyafColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            ],
          ),
        ),
      );
}

class _ReadingFormsSection extends StatelessWidget {
  const _ReadingFormsSection({required this.readings});

  final List<VariantReadingDetail> readings;

  @override
  Widget build(BuildContext context) => _DetailSection(
        title: 'Reading forms',
        subtitle: 'Attested forms associated with this Variant',
        child: readings.isEmpty
            ? const _SectionEmpty(
                message:
                    'No reading forms are recorded for this Variant in the current dataset.',
              )
            : Column(
                children: [
                  for (var index = 0; index < readings.length; index++) ...[
                    if (index > 0) const SizedBox(height: 12),
                    Semantics(
                      container: true,
                      explicitChildNodes: true,
                      label: 'Reading form ${index + 1}',
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 17),
                        decoration: BoxDecoration(
                          color: AtyafColors.backgroundSecondary,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              readings[index].textAr,
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontSize: 25,
                                    height: 1.9,
                                    color: AtyafColors.textPrimary,
                                  ),
                            ),
                          ),
                          if (readings[index].description?.trim().isNotEmpty ==
                              true) ...[
                            const SizedBox(height: 8),
                            Text(
                              readings[index].description!,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AtyafColors.textSecondary,
                                    height: 1.5,
                                  ),
                            ),
                          ],
                        ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      );
}

class _TransmissionSection extends StatelessWidget {
  const _TransmissionSection({required this.readings});

  final List<VariantReadingDetail> readings;

  @override
  Widget build(BuildContext context) {
    final associations = readings
        .expand((reading) => reading.transmissions)
        .toList();

    return _DetailSection(
      title: 'Transmission context',
      subtitle: 'Recorded Qāriʾ → Riwayah → Tariq associations',
      child: associations.isEmpty
          ? const _SectionEmpty(
              message:
                  'No transmission associations are recorded for this Variant in the current dataset. No attribution is inferred from the reading forms.',
            )
          : Column(
              children: [
                for (final reading in readings)
                  if (reading.transmissions.isNotEmpty) ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          reading.textAr,
                          textAlign: TextAlign.right,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                color: AtyafColors.textSecondary,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final association in reading.transmissions)
                      Semantics(
                        container: true,
                        explicitChildNodes: true,
                        label: 'Transmission association: ${association.qariNameEn}, ${association.riwayahNameEn}, ${association.tariqNameEn}',
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: AtyafColors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _HierarchyLine(
                                label: 'Qāriʾ',
                                arabic: association.qariNameAr,
                                english: association.qariNameEn,
                              ),
                              const _HierarchyConnector(),
                              _HierarchyLine(
                                label: 'Riwayah',
                                arabic: association.riwayahNameAr,
                                english: association.riwayahNameEn,
                              ),
                              const _HierarchyConnector(),
                              _HierarchyLine(
                                label: 'Tariq',
                                arabic: association.tariqNameAr,
                                english: association.tariqNameEn,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
              ],
            ),
    );
  }
}

class _HierarchyLine extends StatelessWidget {
  const _HierarchyLine({
    required this.label,
    required this.arabic,
    this.english,
  });

  final String label;
  final String arabic;
  final String? english;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AtyafColors.textMuted,
                  ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  arabic,
                  textDirection: TextDirection.rtl,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AtyafColors.textPrimary,
                      ),
                ),
                if (english?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: 2),
                  Text(
                    english!,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AtyafColors.textSecondary,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
}

class _HierarchyConnector extends StatelessWidget {
  const _HierarchyConnector();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 22, top: 3, bottom: 3),
        child: Container(
          width: 1,
          height: 9,
          color: AtyafColors.dividerStrong,
        ),
      );
}

class _MeaningInsightsSection extends StatelessWidget {
  const _MeaningInsightsSection({required this.insights});

  final List<MeaningInsightDetail> insights;

  @override
  Widget build(BuildContext context) => _DetailSection(
        title: 'Meaning Insights',
        subtitle: 'Documented linguistic and interpretive understanding',
        child: insights.isEmpty
            ? const _SectionEmpty(
                message:
                    'No documented Meaning Insight is available for this Variant in the current dataset. This Variant may still be explored through its reading forms, transmission context, and scholarly references.',
              )
            : Column(
                children: [
                  for (final entry in insights.indexed)
                    Semantics(
                      container: true,
                      explicitChildNodes: true,
                      label: 'Meaning Insight ${entry.$1 + 1}',
                      child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: entry.$2.isAiGenerated
                            ? AtyafColors.aiGeneratedSurface
                            : AtyafColors.meaningSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AtyafColors.dividerSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              _MetadataPill(label: _formatClassificationLabel(entry.$2.type)),
                              _MetadataPill(
                                  label: _formatClassificationLabel(entry.$2.interpretationStatus)),
                              if (entry.$2.isAiGenerated)
                                const _MetadataPill(
                                    label: 'AI-generated explanation'),
                            ],
                          ),
                          if (entry.$2.explanationAr?.trim().isNotEmpty ==
                              true) ...[
                            const SizedBox(height: 12),
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(
                                entry.$2.explanationAr!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      height: 1.8,
                                      color: AtyafColors.textPrimary,
                                    ),
                              ),
                            ),
                          ],
                          if (entry.$2.explanationEn?.trim().isNotEmpty ==
                              true) ...[
                            const SizedBox(height: 8),
                            Text(
                              entry.$2.explanationEn!,
                              textDirection: TextDirection.ltr,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    height: 1.6,
                                    color: AtyafColors.textSecondary,
                                  ),
                            ),
                          ],
                          if (entry.$2.claims.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              'Supporting scholarly claims',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            for (final claim in entry.$2.claims)
                              _ClaimEvidenceTile(claim: claim),
                          ],
                          if (entry.$2.explanationAr?.trim().isNotEmpty != true &&
                              entry.$2.explanationEn?.trim().isNotEmpty != true)
                            const _SectionEmpty(
                              message:
                                  'No explanation text is available for this insight in the current dataset.',
                            ),
                        ],
                      ),
                    ),
                    ),
                ],
              ),
      );
}

class _RulesSection extends StatelessWidget {
  const _RulesSection({required this.rules});

  final List<RuleDetail> rules;

  @override
  Widget build(BuildContext context) => _DetailSection(
        title: 'Related Rules',
        subtitle: 'Rules linked to this Variant in the dataset',
        child: rules.isEmpty
            ? const _SectionEmpty(
                message:
                    'No related Rule is recorded for this Variant in the current dataset.',
              )
            : Column(
                children: [
                  for (final rule in rules)
                    Semantics(
                      container: true,
                      explicitChildNodes: true,
                      label: 'Related Rule: ${rule.nameEn?.trim().isNotEmpty == true ? rule.nameEn : rule.nameAr}',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          rule.nameAr,
                          textDirection: TextDirection.rtl,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        subtitle: (rule.nameEn?.trim().isNotEmpty == true ||
                                rule.descriptionEn?.trim().isNotEmpty == true ||
                                rule.descriptionAr?.trim().isNotEmpty == true)
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (rule.nameEn?.trim().isNotEmpty == true)
                                    Text(
                                      rule.nameEn!,
                                      textDirection: TextDirection.ltr,
                                    ),
                                  if (rule.descriptionEn?.trim().isNotEmpty == true)
                                    Text(
                                      rule.descriptionEn!,
                                      textDirection: TextDirection.ltr,
                                    ),
                                  if (rule.descriptionAr?.trim().isNotEmpty == true)
                                    Text(
                                      rule.descriptionAr!,
                                      textDirection: TextDirection.rtl,
                                    ),
                                ],
                              )
                            : null,
                      ),
                    ),
                ],
              ),
      );
}

class _EvidenceSection extends StatelessWidget {
  const _EvidenceSection({
    required this.claims,
    this.previewCitation,
    this.previewUrl,
  });

  final List<ScholarlyClaimDetail> claims;
  final String? previewCitation;
  final String? previewUrl;

  @override
  Widget build(BuildContext context) => _DetailSection(
        title: 'References and scholarly evidence',
        subtitle: 'Sources remain attached to the claims they support',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (previewCitation?.trim().isNotEmpty == true) ...[
              Semantics(
                container: true,
                explicitChildNodes: true,
                label: 'Development example source citation',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Source for this development example',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AtyafColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        previewCitation!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.8,
                              color: AtyafColors.textPrimary,
                            ),
                      ),
                    ),
                    if (previewUrl?.trim().isNotEmpty == true) ...[
                      const SizedBox(height: 6),
                      SelectableText(
                        previewUrl!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AtyafColors.accentPrimary,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (claims.isEmpty)
              const _SectionEmpty(
                message:
                    'No additional scholarly claims are recorded outside the Meaning Insight sections.',
              )
            else
              for (final claim in claims)
                _ClaimEvidenceTile(claim: claim),
          ],
        ),
      );
}

class _ClaimEvidenceTile extends StatelessWidget {
  const _ClaimEvidenceTile({required this.claim});

  final ScholarlyClaimDetail claim;

  @override
  Widget build(BuildContext context) {
    final claimText = claim.textAr?.trim().isNotEmpty == true
        ? claim.textAr!.trim()
        : claim.textEn?.trim().isNotEmpty == true
            ? claim.textEn!.trim()
            : claim.id;
    final accessibleClaimText = claimText.length > 120
        ? '${claimText.substring(0, 120)}…'
        : claimText;

    return Semantics(
        container: true,
        explicitChildNodes: true,
        label: 'Scholarly claim: ${claim.subjectLabel}, ${claim.claimType}, $accessibleClaimText',
        child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AtyafColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _MetadataPill(label: claim.subjectLabel),
                _MetadataPill(label: _formatClassificationLabel(claim.claimType)),
                _MetadataPill(
                    label: 'Verification: ${_formatClassificationLabel(claim.verificationStatus)}'),
              ],
            ),
            if (claim.textAr?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 10),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  claim.textAr!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.8,
                        color: AtyafColors.textPrimary,
                      ),
                ),
              ),
            ],
            if (claim.textEn?.trim().isNotEmpty == true) ...[
              const SizedBox(height: 8),
              Text(
                claim.textEn!,
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      color: AtyafColors.textSecondary,
                    ),
              ),
            ],
            const SizedBox(height: 12),
            if (claim.references.isEmpty)
              const _SectionEmpty(
                message:
                    'No reference is linked to this claim in the current dataset.',
              )
            else
              for (final reference in claim.references)
                _ReferenceTile(reference: reference),
          ],
        ),
        ),
      );
  }
}

class _ReferenceTile extends StatefulWidget {
  const _ReferenceTile({required this.reference});

  final ScholarlyReferenceDetail reference;

  @override
  State<_ReferenceTile> createState() => _ReferenceTileState();
}

class _ReferenceTileState extends State<_ReferenceTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final reference = widget.reference;
    final title = reference.titleAr?.trim().isNotEmpty == true
        ? reference.titleAr!
        : reference.titleEn?.trim().isNotEmpty == true
            ? reference.titleEn!
            : 'Untitled reference';
    final author = reference.authorAr?.trim().isNotEmpty == true
        ? reference.authorAr
        : reference.authorEn?.trim().isNotEmpty == true
            ? reference.authorEn
            : null;

    return Material(
      color: Colors.transparent,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: title,
        expanded: _isExpanded,
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 10),
          onExpansionChanged: (expanded) {
            setState(() => _isExpanded = expanded);
          },
          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  textDirection: reference.titleAr?.trim().isNotEmpty == true
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              IconButton(
                tooltip: 'Copy reference details',
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
                onPressed: () => _copyReferenceDetails(context, reference),
                icon: const Icon(Icons.copy_rounded),
              ),
            ],
          ),
          subtitle: author == null
              ? null
              : Text(
                  author,
                  textDirection: reference.authorAr?.trim().isNotEmpty == true
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                ),
          children: [
            _ReferenceMetadata(reference: reference),
          ],
        ),
      ),
    );
  }
}

Future<void> _copyReferenceDetails(
  BuildContext context,
  ScholarlyReferenceDetail reference,
) async {
  final title = reference.titleAr?.trim().isNotEmpty == true
      ? reference.titleAr!.trim()
      : reference.titleEn?.trim().isNotEmpty == true
          ? reference.titleEn!.trim()
          : 'Untitled reference';
  final author = reference.authorAr?.trim().isNotEmpty == true
      ? reference.authorAr!.trim()
      : reference.authorEn?.trim().isNotEmpty == true
          ? reference.authorEn!.trim()
          : null;
  final details = <String>[
    title,
    if (author != null) 'Author: $author',
    if (reference.edition?.trim().isNotEmpty == true)
      'Edition: ${reference.edition!.trim()}',
    if (reference.publisher?.trim().isNotEmpty == true)
      'Publisher: ${reference.publisher!.trim()}',
    if (reference.publicationYear?.trim().isNotEmpty == true)
      'Year: ${reference.publicationYear!.trim()}',
    if (reference.volume?.trim().isNotEmpty == true)
      'Volume: ${reference.volume!.trim()}',
    if (reference.page?.trim().isNotEmpty == true)
      'Page: ${reference.page!.trim()}',
    if (reference.sourceLocator?.trim().isNotEmpty == true)
      'Source locator: ${reference.sourceLocator!.trim()}',
    if (reference.citationDetail?.trim().isNotEmpty == true)
      'Citation: ${reference.citationDetail!.trim()}',
    if (reference.quotationAr?.trim().isNotEmpty == true)
      'Original quotation: ${reference.quotationAr!.trim()}',
    if (reference.quotationEn?.trim().isNotEmpty == true)
      'Translation / note: ${reference.quotationEn!.trim()}',
  ];

  await Clipboard.setData(ClipboardData(text: details.join('\n')));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Reference details copied')),
  );
}

class _ReferenceMetadata extends StatelessWidget {
  const _ReferenceMetadata({required this.reference});

  final ScholarlyReferenceDetail reference;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (reference.edition?.trim().isNotEmpty == true) 'Edition: ${reference.edition}',
      if (reference.publisher?.trim().isNotEmpty == true)
        'Publisher: ${reference.publisher}',
      if (reference.publicationYear?.trim().isNotEmpty == true)
        'Year: ${reference.publicationYear}',
      if (reference.volume?.trim().isNotEmpty == true) 'Volume: ${reference.volume}',
      if (reference.page?.trim().isNotEmpty == true) 'Page: ${reference.page}',
      if (reference.sourceLocator?.trim().isNotEmpty == true)
        'Source locator: ${reference.sourceLocator}',
      if (reference.citationDetail?.trim().isNotEmpty == true)
        'Citation: ${reference.citationDetail}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final detail in details)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(
              detail,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AtyafColors.textSecondary,
                  ),
            ),
          ),
        if (reference.quotationAr?.trim().isNotEmpty == true) ...[
          const SizedBox(height: 8),
          const Text('Original quotation'),
          const SizedBox(height: 5),
          Directionality(
            textDirection: TextDirection.rtl,
            child: SelectableText(
              reference.quotationAr!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.8,
                    color: AtyafColors.textPrimary,
                  ),
            ),
          ),
        ],
        if (reference.quotationEn?.trim().isNotEmpty == true) ...[
          const SizedBox(height: 8),
          const Text('Translation / note'),
          SelectableText(
            reference.quotationEn!,
            textDirection: TextDirection.ltr,
          ),
        ],
        if (details.isEmpty &&
            reference.quotationAr?.trim().isNotEmpty != true &&
            reference.quotationEn?.trim().isNotEmpty != true)
          const _SectionEmpty(
            message:
                'Additional bibliographic details are not available in the current dataset.',
          ),
      ],
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AtyafColors.backgroundElevated,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: AtyafColors.dividerSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AtyafColors.textPrimary,
                    ),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AtyafColors.textMuted,
                    ),
              ),
            ],
            const SizedBox(height: 15),
            child,
          ],
        ),
      );
}

class _SectionEmpty extends StatelessWidget {
  const _SectionEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AtyafColors.textMuted,
                height: 1.55,
              ),
        ),
      );
}

String _formatClassificationLabel(String value) {
  final normalized = value.trim().replaceAll('_', ' ');
  if (normalized.isEmpty) return value;

  return normalized
      .split(RegExp(r'\s+'))
      .map((word) {
        if (word.toLowerCase() == 'ai') return 'AI';
        if (word.isEmpty) return word;
        return '${word[0].toUpperCase()}${word.substring(1)}';
      })
      .join(' ');
}

class _MetadataPill extends StatelessWidget {
  const _MetadataPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        container: true,
        label: label,
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: AtyafColors.backgroundElevated,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AtyafColors.textSecondary,
                  ),
            ),
          ),
        ),
      );
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AtyafColors.error, size: 32),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  'This Variant could not be loaded from the current dataset.',
                textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
}
