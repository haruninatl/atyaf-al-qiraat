import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class AtyafSectionHeading extends StatelessWidget {
  const AtyafSectionHeading({required this.title, this.subtitle, super.key});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AtyafColors.textMuted)),
          ],
        ],
      );
}
