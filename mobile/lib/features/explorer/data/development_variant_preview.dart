import 'variant_explorer_repository.dart';

/// A source-traceable, development-only example used while the first
/// approved production dataset is being prepared.
///
/// This is deliberately not inserted into the user's local scholarly database.
const developmentVariantPreviewItems = <VariantExplorerItem>[
  VariantExplorerItem(
    id: 'preview-al-fatihah-1-4-malik',
    variantCode: 'PREVIEW-001',
    surahNumber: 1,
    ayahNumber: 4,
    readingForms: ['مَالِكِ يَوْمِ الدِّينِ', 'مَلِكِ يَوْمِ الدِّينِ'],
    hasMeaningInsights: false,
    isDevelopmentPreview: true,
    sourceCitation:
        'أحمد بن الحسين بن مِهْران، المبسوط في القراءات العشر، تحقيق سبيع حمزة حاكيمي، مجمع اللغة العربية بدمشق، ١٩٨١م، ص ٨٢.',
    sourceUrl: 'https://www.islamarchive.cc/ketab_content/4114/p-82',
  ),
];
