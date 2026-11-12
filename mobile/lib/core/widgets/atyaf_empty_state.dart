import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class AtyafEmptyState extends StatelessWidget {
  const AtyafEmptyState({required this.title, required this.message, super.key});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AtyafColors.backgroundSecondary,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AtyafColors.dividerSubtle),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(color: AtyafColors.accentSoft, shape: BoxShape.circle),
              child: const Icon(Icons.auto_stories_outlined, color: AtyafColors.accentPrimary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(message, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      );
}
