import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/atyaf_empty_state.dart';
import '../../../core/widgets/atyaf_primary_button.dart';
import '../../../core/widgets/atyaf_section_heading.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _announceFutureScreen(BuildContext context, String name) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$name is scheduled for a later implementation stage.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 36),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const _BrandHeader(),
                      const SizedBox(height: 34),
                      const _Introduction(),
                      const SizedBox(height: 26),
                      _SearchEntry(
                        onTap: () => _announceFutureScreen(context, 'Search'),
                      ),
                      const SizedBox(height: 14),
                      AtyafPrimaryButton(
                        label: 'Explore Variants',
                        onPressed: () => _announceFutureScreen(context, 'Variant Explorer'),
                      ),
                      const SizedBox(height: 34),
                      const _LearningJourney(),
                      const SizedBox(height: 30),
                      const AtyafSectionHeading(
                        title: 'A place for thoughtful study',
                        subtitle: 'Explore authentic readings through their documented context and insights.',
                      ),
                      const SizedBox(height: 14),
                      const AtyafEmptyState(
                        title: 'Begin with a Variant',
                        message: 'Approved study material will appear here when a local dataset is available. This screen does not invent scholarly examples, interpretations, or study history.',
                      ),
                      const SizedBox(height: 26),
                      const _Footer(),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AtyafColors.accentSoft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.auto_awesome_outlined, color: AtyafColors.accentPrimary, size: 24),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AtyafColors.accentSoft.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'أَطْيَافُ الْقِرَاءَات',
                  textDirection: TextDirection.rtl,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 22,
                        height: 1.65,
                        fontWeight: FontWeight.w800,
                        color: AtyafColors.accentPrimary,
                        letterSpacing: 0.15,
                      ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'AṬYĀF AL-QIRĀʾĀT',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AtyafColors.textMuted,
                        letterSpacing: 1.25,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
      );
}

class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 2,
            decoration: BoxDecoration(
              color: AtyafColors.meaningPrimary.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 19),
          Text(
            'Discover the shades of authentic readings.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 29,
                  height: 1.22,
                  letterSpacing: -0.65,
                ),
          ),
          const SizedBox(height: 13),
          Text(
            'A scholarly space to discover reading differences, explore documented insights, and follow the evidence behind them.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 18),
          Text(
            'One Revelation. Many Authentic Readings. Countless Shades of Meaning.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AtyafColors.meaningPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
          ),
        ],
      );
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Search Qur’anic locations, reading forms, and scholarly records',
        child: Material(
          color: AtyafColors.backgroundElevated,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AtyafColors.dividerSubtle),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search_rounded, color: AtyafColors.textMuted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Search locations, reading forms, and sources',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AtyafColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _LearningJourney extends StatelessWidget {
  const _LearningJourney();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        decoration: BoxDecoration(
          color: AtyafColors.backgroundElevated,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AtyafColors.dividerSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('The path of discovery', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 7),
            Text('Each step opens a way to deeper understanding.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 21),
            const _JourneyStep(
              number: '01',
              title: 'Variant',
              description: 'Encounter an authentic reading difference.',
              color: AtyafColors.accentPrimary,
              surface: AtyafColors.accentSoft,
            ),
            const _JourneyStep(
              number: '02',
              title: 'Meaning',
              description: 'Explore documented linguistic and interpretive insights when available.',
              color: AtyafColors.meaningPrimary,
              surface: AtyafColors.meaningSurface,
            ),
            const _JourneyStep(
              number: '03',
              title: 'Understanding',
              description: 'Trace explanations to their scholarly evidence.',
              color: AtyafColors.referencePrimary,
              surface: AtyafColors.referenceSurface,
              isLast: true,
            ),
          ],
        ),
      );
}

class _JourneyStep extends StatelessWidget {
  const _JourneyStep({
    required this.number,
    required this.title,
    required this.description,
    required this.color,
    required this.surface,
    this.isLast = false,
  });

  final String number;
  final String title;
  final String description;
  final Color color;
  final Color surface;
  final bool isLast;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: surface, shape: BoxShape.circle),
                  child: Text(
                    number,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 1,
                    height: 28,
                    margin: const EdgeInsets.only(top: 5),
                    color: AtyafColors.dividerStrong,
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(description, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const Divider(),
          const SizedBox(height: 16),
          Text(
            'A scholarly exploration of the Ten Canonical Qirāʾāt',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AtyafColors.textMuted),
          ),
        ],
      );
}
