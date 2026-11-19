import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/quran/surah_names.dart';
import '../data/variant_explorer_repository.dart';

/// Presents the attested reading forms as the focal point of a Variant card.
class VariantCard extends StatelessWidget {
  const VariantCard({super.key, required this.item, required this.onTap});

  final VariantExplorerItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasEnglishDescription =
        item.descriptionEn?.trim().isNotEmpty == true;
    final description =
        hasEnglishDescription ? item.descriptionEn : item.descriptionAr;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AtyafColors.backgroundElevated,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AtyafColors.dividerSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.isDevelopmentPreview) ...[
            Semantics(
              container: true,
              label:
                  'Development preview. Not part of an approved production dataset.',
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    const Icon(
                      Icons.science_outlined,
                      size: 14,
                      color: AtyafColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Development preview',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AtyafColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.open_in_new_rounded,
                      size: 16,
                      color: AtyafColors.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            decoration: BoxDecoration(
              color: AtyafColors.backgroundSecondary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Text(
                  'Reading forms',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AtyafColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 14),
                if (item.readingForms.isNotEmpty)
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 18,
                    runSpacing: 12,
                    children: [
                      for (var index = 0;
                          index < item.readingForms.length;
                          index++)
                        Semantics(
                          container: true,
                          explicitChildNodes: true,
                          label: 'Reading form ${index + 1}',
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 3,
                              ),
                              child: Text(
                                item.readingForms[index],
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontSize: 32,
                                      height: 1.8,
                                      fontWeight: FontWeight.w500,
                                      color: AtyafColors.textPrimary,
                                    ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                else
                  Text(
                    'Reading forms are not available in this dataset.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AtyafColors.textMuted,
                        ),
                  ),
              ],
            ),
          ),
          if (description?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 16),
            Text(
              description!,
              textDirection:
                  hasEnglishDescription ? TextDirection.ltr : TextDirection.rtl,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AtyafColors.textSecondary,
                    height: 1.5,
                  ),
            ),
          ],
          const SizedBox(height: 17),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                container: true,
                explicitChildNodes: true,
                label: 'Qur’anic location: Surah ${item.surahNumber}, Ayah ${item.ayahNumber}',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        'سورة ${arabicSurahNameForNumber(item.surahNumber) ?? item.surahNumber}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AtyafColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Surah ${item.surahNumber} · Ayah ${item.ayahNumber}',
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AtyafColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
              if (item.hasMeaningInsights)
                Semantics(
                  container: true,
                  label: 'Meaning insights available',
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 15,
                          color: AtyafColors.meaningPrimary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Meaning insights',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AtyafColors.meaningPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              Semantics(
                container: true,
                explicitChildNodes: true,
                label: 'Variant identifier: ${item.variantCode}',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.variantCode,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AtyafColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AtyafColors.textMuted,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
        ),
      ),
    );
  }
}
