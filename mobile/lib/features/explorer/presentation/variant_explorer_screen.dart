import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/quran/surah_names.dart';
import '../../../core/widgets/atyaf_empty_state.dart';
import '../data/variant_explorer_repository.dart';
import 'variant_card.dart';
import '../../variant_detail/presentation/variant_detail_screen.dart';

class VariantExplorerScreen extends ConsumerStatefulWidget {
  const VariantExplorerScreen({
    super.key,
    this.searchMode = false,
  });

  final bool searchMode;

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
  bool _transmissionOnly = false;
  _VariantSortOrder _sortOrder = _VariantSortOrder.quranicLocation;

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
            Text(widget.searchMode ? 'Search' : 'Variants'),
            Text(
              widget.searchMode
                  ? 'البحث في الاختلافات القرائية'
                  : 'استكشاف الاختلافات القرائية',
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
              loading: () => Center(
                child: Semantics(
                  liveRegion: true,
                  label: 'Loading Variants',
                  child: CircularProgressIndicator(),
                ),
              ),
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
        children: [
          const SizedBox(height: 40),
          AtyafEmptyState(
            title: widget.searchMode
                ? 'No study dataset is available yet.'
                : 'No Variants are available to explore yet.',
            message: widget.searchMode
                ? 'The application is ready, but no approved Variant dataset has been installed on this device.'
                : 'The current local dataset does not contain any Variant records.',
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
    final hasAnyTransmission =
        allItems.any((item) => item.hasTransmissionInfo);
    final normalizedQuery = normalizeArabicForSearch(_query.trim());

    final filteredItems = allItems.where((item) {
      if (_selectedSurah != null && item.surahNumber != _selectedSurah) {
        return false;
      }
      if (_meaningOnly && !item.hasMeaningInsights) return false;
      if (_transmissionOnly && !item.hasTransmissionInfo) return false;
      if (normalizedQuery.isEmpty) return true;

      final searchable = [
        item.variantCode,
        item.descriptionAr ?? '',
        item.descriptionEn ?? '',
        item.sourceCitation ?? '',
        item.surahNumber.toString(),
        item.ayahNumber.toString(),
        '${item.surahNumber}:${item.ayahNumber}',
        'سورة ${arabicSurahNameForNumber(item.surahNumber) ?? ''}',
        arabicSurahNameForNumber(item.surahNumber) ?? '',
        '${arabicSurahNameForNumber(item.surahNumber) ?? ''} ${item.ayahNumber}',
        'سورة ${arabicSurahNameForNumber(item.surahNumber) ?? ''} ${item.ayahNumber}',
        ...item.readingForms,
        ...item.searchableMetadata,
      ].join(' ');
      return normalizeArabicForSearch(searchable).contains(normalizedQuery);
    }).toList()
      ..sort((a, b) {
        if (normalizedQuery.isNotEmpty) {
          final aMatchRank = _exactSearchMatchRank(a, normalizedQuery);
          final bMatchRank = _exactSearchMatchRank(b, normalizedQuery);
          final matchComparison = aMatchRank.compareTo(bMatchRank);
          if (matchComparison != 0) return matchComparison;
        }

        final locationComparison = a.surahNumber.compareTo(b.surahNumber) != 0
            ? a.surahNumber.compareTo(b.surahNumber)
            : a.ayahNumber.compareTo(b.ayahNumber);
        if (_sortOrder == _VariantSortOrder.variantCode) {
          final codeComparison = a.variantCode.compareTo(b.variantCode);
          if (codeComparison != 0) return codeComparison;
        }
        if (locationComparison != 0) return locationComparison;
        return a.variantCode.compareTo(b.variantCode);
      });

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 30),
      itemCount: filteredItems.isEmpty ? 2 : filteredItems.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                container: true,
                hint: 'Search locations, reading forms, transmission names, or sources',
                child: TextField(
                controller: _searchController,
                autofocus: widget.searchMode,
                textDirection: RegExp(r'[\u0600-\u06FF]').hasMatch(_query)
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  labelText: 'Search Variants',
                  hintText: 'Search locations, reading forms, transmission names, or sources',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : Semantics(
                          container: true,
                          label: 'Clear search',
                          button: true,
                          onTap: _clearSearch,
                          child: ExcludeSemantics(
                            child: IconButton(
                              tooltip: 'Clear search',
                              onPressed: _clearSearch,
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ),
                        ),
                ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _SortFilter(
                    selectedSortOrder: _sortOrder,
                    onChanged: (value) {
                      if (value != null) setState(() => _sortOrder = value);
                    },
                  ),
                  if (surahNumbers.length > 1)
                    _SurahFilter(
                      surahNumbers: surahNumbers,
                      selectedSurah: _selectedSurah,
                      onChanged: (value) =>
                          setState(() => _selectedSurah = value),
                    ),
                  if (hasAnyInsights)
                    FilterChip(
                      label: const Text('Documented Meaning Insights'),
                      selected: _meaningOnly,
                      onSelected: (value) =>
                          setState(() => _meaningOnly = value),
                    ),
                  if (hasAnyTransmission)
                    FilterChip(
                      label: const Text('Recorded transmission information'),
                      selected: _transmissionOnly,
                      onSelected: (value) =>
                          setState(() => _transmissionOnly = value),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(
                  '${filteredItems.length} ${filteredItems.length == 1 ? 'Variant' : 'Variants'}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AtyafColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          );
        }

        if (filteredItems.isEmpty) {
          return _NoMatchingVariants(
            onClear: _clearFilters,
            hasActiveFilters: _selectedSurah != null ||
                _meaningOnly ||
                _transmissionOnly,
          );
        }

        final item = filteredItems[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: VariantCard(
            item: item,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => VariantDetailScreen(variantId: item.id),
              ),
            ),
          ),
        );
      },
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedSurah = null;
      _meaningOnly = false;
      _transmissionOnly = false;
    });
  }
}

int _exactSearchMatchRank(
  VariantExplorerItem item,
  String normalizedQuery,
) {
  final surahName = arabicSurahNameForNumber(item.surahNumber) ?? '';
  final exactVariantCode =
      normalizeArabicForSearch(item.variantCode) == normalizedQuery;
  final normalizedSurahName = normalizeArabicForSearch(surahName);
  final exactLocation = normalizedQuery == '${item.surahNumber}:${item.ayahNumber}' ||
      normalizedQuery == normalizedSurahName ||
      normalizedQuery == normalizeArabicForSearch('سورة $surahName') ||
      normalizedQuery == '$normalizedSurahName ${item.ayahNumber}' ||
      normalizedQuery == 'سورة $normalizedSurahName ${item.ayahNumber}';
  final exactReadingForm = item.readingForms.any(
    (form) => normalizeArabicForSearch(form) == normalizedQuery,
  );
  final exactMetadata = item.searchableMetadata.any(
    (value) => normalizeArabicForSearch(value) == normalizedQuery,
  );
  if (exactVariantCode) return 0;
  if (exactLocation || exactReadingForm) return 1;
  if (exactMetadata) return 2;
  return 3;
}

enum _VariantSortOrder { quranicLocation, variantCode }

class _SortFilter extends StatelessWidget {
  const _SortFilter({
    required this.selectedSortOrder,
    required this.onChanged,
  });

  final _VariantSortOrder selectedSortOrder;
  final ValueChanged<_VariantSortOrder?> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 210,
        child: InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Sort',
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          ),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Sort Variants',
            value: selectedSortOrder == _VariantSortOrder.quranicLocation
                ? 'Qur’anic order'
                : 'Variant code',
            child: DropdownButtonHideUnderline(
              child: DropdownButton<_VariantSortOrder>(
                value: selectedSortOrder,
              isDense: true,
              isExpanded: true,
            items: const [
              DropdownMenuItem(
                value: _VariantSortOrder.quranicLocation,
                child: Text('Qur’anic order'),
              ),
              DropdownMenuItem(
                value: _VariantSortOrder.variantCode,
                child: Text('Variant code'),
              ),
            ],
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      );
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
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          label: 'Filter by Surah',
          value: selectedSurah == null ? 'All Surahs' : 'Surah $selectedSurah',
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
        ),
      );
}

class _NoMatchingVariants extends StatelessWidget {
  const _NoMatchingVariants({
    required this.onClear,
    required this.hasActiveFilters,
  });

  final VoidCallback onClear;
  final bool hasActiveFilters;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Column(
          children: [
            AtyafEmptyState(
              title: hasActiveFilters
                  ? 'No Variants match these filters.'
                  : 'No matching records found.',
              message: hasActiveFilters
                  ? 'Clear one or more filters to broaden the results.'
                  : 'Try a different spelling, Qur’anic location, or search term.',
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
              Semantics(
                liveRegion: true,
                child: Text(
                  'The local Variant data could not be loaded.',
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

/// Removes common Arabic vowel and recitation marks for matching only.
/// Stored and displayed source text is never modified.
String normalizeArabicForSearch(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[\u064B-\u0652\u0670]'), '')
    .replaceAllMapped(
      RegExp(r'[\u0660-\u0669\u06F0-\u06F9]'),
      (match) {
        final digit = match.group(0)!.codeUnitAt(0);
        final asciiDigit = digit >= 0x06F0
            ? digit - 0x06F0 + 0x30
            : digit - 0x0660 + 0x30;
        return String.fromCharCode(asciiDigit);
      },
    );
