import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/atyaf_empty_state.dart';
import '../data/variant_explorer_repository.dart';

class VariantExplorerScreen extends ConsumerStatefulWidget {
  const VariantExplorerScreen({super.key});

  @override
  ConsumerState<VariantExplorerScreen> createState() =>
      _VariantExplorerScreenState();
}

class _VariantExplorerScreenState
    extends ConsumerState<VariantExplorerScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  int? _selectedSurah;
  bool _meaningOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(variantExplorerItemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Variants'),
            Text(
              'استكشاف الاختلافات القرائية',
              textDirection: TextDirection.rtl,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AtyafColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: items.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _ExplorerError(
                onRetry: () => ref.invalidate(variantExplorerItemsProvider),
              ),
              data: (allItems) => _buildResults(context, allItems),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    List<VariantExplorerItem> allItems,
  ) {
    if (allItems.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(22),
        children: const [
          SizedBox(height: 40),
          AtyafEmptyState(
            title: 'No Variants are available to explore yet.',
            message:
                'The current local dataset does not contain any Variant records.',
          ),
        ],
      );
    }

    final surahNumbers = allItems
        .map((item) => item.surahNumber)
        .toSet()
        .toList()
      ..sort();
    final hasAnyInsights = allItems.any((item) => item.hasMeaningInsights);
    final normalizedQuery = _query.trim().toLowerCase();

    final filteredItems = allItems.where((item) {
      if (_selectedSurah != null && item.surahNumber != _selectedSurah) {
        return false;
      }
      if (_meaningOnly && !item.hasMeaningInsights) return false;
      if (normalizedQuery.isEmpty) return true;

      final searchable = [
        item.variantCode,
        item.descriptionAr ?? '',
        item.descriptionEn ?? '',
        '${item.surahNumber}:${item.ayahNumber}',
        ...item.readingForms,
      ].join(' ').toLowerCase();
      return searchable.contains(normalizedQuery);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
      children: [
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Search locations, reading forms, or descriptions',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (surahNumbers.length > 1)
              _SurahFilter(
                surahNumbers: surahNumbers,
                selectedSurah: _selectedSurah,
                onChanged: (value) => setState(() => _selectedSurah = value),
              ),
            if (hasAnyInsights)
              FilterChip(
                label: const Text('Documented Meaning Insights'),
                selected: _meaningOnly,
                onSelected: (value) => setState(() => _meaningOnly = value),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (filteredItems.isNotEmpty)
          Text(
            '${filteredItems.length} ${filteredItems.length == 1 ? 'Variant' : 'Variants'}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AtyafColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
          ),
        if (filteredItems.isEmpty)
          _NoMatchingVariants(
            onClear: _clearFilters,
          )
        else ...[
          const SizedBox(height: 8),
          for (final item in filteredItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _VariantListItem(
                item: item,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Variant Detail is the next study screen.',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ),
        ],
      ],
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedSurah = null;
      _meaningOnly = false;
    });
  }
}

class _SurahFilter extends StatelessWidget {
  const _SurahFilter({
    required this.surahNumbers,
    required this.selectedSurah,
    required this.onChanged,
  });

  final List<int> surahNumbers;
  final int? selectedSurah;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Surah',
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int?>(
            value: selectedSurah,
            isDense: true,
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('All'),
              ),
              for (final number in surahNumbers)
                DropdownMenuItem<int?>(
                  value: number,
                  child: Text('Surah $number'),
                ),
            ],
            onChanged: onChanged,
          ),
        ),
      );
}

class _VariantListItem extends StatelessWidget {
  const _VariantListItem({required this.item, required this.onTap});

  final VariantExplorerItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final description = item.descriptionEn?.trim().isNotEmpty == true
        ? item.descriptionEn
        : item.descriptionAr;

    return Material(
      color: AtyafColors.backgroundElevated,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(17, 16, 17, 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AtyafColors.dividerSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 17,
                    color: AtyafColors.textMuted,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Surah ${item.surahNumber} · Ayah ${item.ayahNumber}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AtyafColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AtyafColors.textMuted,
                  ),
                ],
              ),
              if (item.readingForms.isNotEmpty) ...[
                const SizedBox(height: 13),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: [
                    for (final form in item.readingForms)
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          form,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontSize: 25,
                                height: 1.8,
                                color: AtyafColors.textPrimary,
                              ),
                        ),
                      ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 9),
                Text(
                  'Reading forms are not available in this dataset.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AtyafColors.textMuted,
                      ),
                ),
              ],
              if (description?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 8),
                Text(
                  description!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              if (item.hasMeaningInsights) ...[
                const SizedBox(height: 11),
                Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 16,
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
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NoMatchingVariants extends StatelessWidget {
  const _NoMatchingVariants({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          children: [
            const AtyafEmptyState(
              title: 'No matching records found.',
              message:
                  'Try a different spelling, Qur’anic location, or search term.',
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onClear,
              child: const Text('Clear search and filters'),
            ),
          ],
        ),
      );
}

class _ExplorerError extends StatelessWidget {
  const _ExplorerError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AtyafColors.error,
                size: 32,
              ),
              const SizedBox(height: 12),
              Text(
                'The local Variant data could not be loaded.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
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
