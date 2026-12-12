import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../data/variant_explorer_repository.dart';

/// A deliberately limited opening surface for the first Explorer preview.
/// This is not the full Variant Detail experience.
class VariantEntryPreviewSheet extends StatelessWidget {
  const VariantEntryPreviewSheet({super.key, required this.item});

  final VariantExplorerItem item;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AtyafColors.dividerStrong,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Variant preview',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  item.variantCode,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AtyafColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Surah ${item.surahNumber} · Ayah ${item.ayahNumber}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AtyafColors.textSecondary,
                  ),
            ),
            if (item.isDevelopmentPreview) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AtyafColors.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Development preview — source-traceable example, not yet part of an approved production dataset.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AtyafColors.textSecondary,
                        height: 1.45,
                      ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            Text(
              'Reading forms',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AtyafColors.textMuted,
                  ),
            ),
            const SizedBox(height: 12),
            for (final form in item.readingForms)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AtyafColors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    form,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 25,
                          height: 1.8,
                          color: AtyafColors.textPrimary,
                        ),
                  ),
                ),
              ),
            if (item.sourceCitation != null) ...[
              const SizedBox(height: 12),
              Text(
                'Source reference',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AtyafColors.textMuted,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                item.sourceCitation!,
                textDirection: TextDirection.rtl,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.7,
                      color: AtyafColors.textSecondary,
                    ),
              ),
              if (item.sourceUrl != null) ...[
                const SizedBox(height: 8),
                SelectableText(
                  item.sourceUrl!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AtyafColors.accentPrimary,
                      ),
                ),
              ],
            ],
            const SizedBox(height: 20),
            Text(
              'This preview is limited to the reading forms, Qur’anic location, and source reference. Full Variant Detail is not implemented yet.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AtyafColors.textMuted,
                    height: 1.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
