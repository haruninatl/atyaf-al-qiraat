import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../data/variant_explorer_repository.dart';

/// A compact, neutral presentation of one Variant in the Explorer list.
///
/// The Variant remains the card's identity; reading forms and documented
/// Meaning Insights are supporting information.
class VariantCard extends StatelessWidget {
  const VariantCard({super.key, required this.item});

  final VariantExplorerItem item;

  @override
  Widget build(BuildContext context) {
    final description = item.descriptionEn?.trim().isNotEmpty == true
        ? item.descriptionEn
        : item.descriptionAr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 17),
      decoration: BoxDecoration(
        color: AtyafColors.backgroundElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AtyafColors.dividerSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Variant ${item.variantCode}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AtyafColors.accentPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.menu_book_outlined,
                size: 16,
                color: AtyafColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                'Surah ${item.surahNumber} · Ayah ${item.ayahNumber}',
                textDirection: TextDirection.ltr,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AtyafColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            'Reading forms',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AtyafColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
          ),
          if (item.readingForms.isNotEmpty) ...[
            const SizedBox(height: 9),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final form in item.readingForms)
                  Container(
                    constraints: const BoxConstraints(minHeight: 54),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AtyafColors.backgroundSecondary,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: AtyafColors.dividerSubtle),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        form,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 25,
                              height: 1.7,
                              color: AtyafColors.textPrimary,
                            ),
                      ),
                    ),
                  ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 7),
            Text(
              'Reading forms are not available in this dataset.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AtyafColors.textMuted,
                  ),
            ),
          ],
          if (description?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 13),
            Text(
              description!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (item.hasMeaningInsights) ...[
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AtyafColors.meaningSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 15,
                    color: AtyafColors.meaningPrimary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Documented Meaning Insights',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AtyafColors.meaningPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
