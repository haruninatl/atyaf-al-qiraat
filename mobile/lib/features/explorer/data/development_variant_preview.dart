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
    hasMeaningInsights: true,
    isDevelopmentPreview: true,
    sourceCitation:
        'أحمد بن الحسين بن مِهْران، المبسوط في القراءات العشر، تحقيق سبيع حمزة حاكيمي، مجمع اللغة العربية بدمشق، ١٩٨١م، ص ٨٢.',
    sourceUrl: 'https://www.islamarchive.cc/ketab_content/4114/p-82',
  ),
  VariantExplorerItem(
    id: 'preview-al-fatihah-1-6-sirat',
    variantCode: 'PREVIEW-002',
    surahNumber: 1,
    ayahNumber: 6,
    readingForms: [
      'الصِّرَاطَ الْمُسْتَقِيمَ',
      'السِّرَاطَ الْمُسْتَقِيمَ',
    ],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف صوتي في أداء الصاد والسين، وقد صنفه ابن الجزري ضمن اختلاف اللغات.',
    descriptionEn:
        'A phonetic variation in the realization of ṣād and sīn. Ibn al-Jazari classifies this as linguistic variation, not a change in meaning.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن محمد ابن الجزري، النشر في القراءات العشر، ج١، باب ذكر اختلافهم في سورة أم القرآن.',
    sourceUrl:
        'https://ar.wikisource.org/wiki/النشر_في_القراءات_العشر/الجزء_الأول',
  ),
];
