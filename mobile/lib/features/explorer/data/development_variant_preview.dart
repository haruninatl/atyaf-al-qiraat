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
    hasTransmissionInfo: false,
    isDevelopmentPreview: true,
    sourceCitation:
        'أحمد بن الحسين بن مِهْران، المبسوط في القراءات العشر، تحقيق سبيع حمزة حاكيمي، مجمع اللغة العربية بدمشق، ص ٨٦ (تراث، عارض ص ٨١).',
    sourceUrl: 'https://turath.io/book/36104?page=81',
    searchableMetadata: [
      'الطَّبَرِي', 'الطبري', 'محمد بن جرير الطبري',
      'جَامِعُ الْبَيَان', 'جامع البيان',
    ],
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
        'نقل ابن الجزري وجوهًا متعددة: السين عن رويس وبعض روايات قنبل، والإشمام عن حمزة مع اختلاف الرواية عن خلاد. وتفاصيل الطرق غير مستوعبة في هذه البطاقة.',
    descriptionEn:
        'Ibn al-Jazari records several transmission-specific treatments: sīn with Ruways and some reports from Qunbul, and ishmām in Ḥamzah’s transmissions with differing reports from Khallād. This card does not attempt to enumerate the detailed routes.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن محمد ابن الجزري، النشر في القراءات العشر، ج١، باب ذكر اختلافهم في سورة أم القرآن.',
    sourceUrl:
        'https://www.islamweb.net/ar/library/content/70/83/ذكر-اختلافهم-في-سورة-أم-القرآن',
  ),
  VariantExplorerItem(
    id: 'preview-al-baqarah-2-259-nunshiru',
    variantCode: 'PREVIEW-003',
    surahNumber: 2,
    ayahNumber: 259,
    readingForms: [
      'كَيْفَ نُنْشِرُهَا',
      'كَيْفَ نُنْشِزُهَا',
    ],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف في حرف الراء والزاي، يتصل بأصلين لغويين متقاربين وتوجيهين في تصوير إحياء العظام.',
    descriptionEn:
        'A rāʾ/zāy variation connected to two related lexical roots and complementary descriptions of the bones being restored to life.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن جرير الطبري، جامع البيان عن تأويل آي القرآن، تفسير سورة البقرة، الآية ٢٥٩.',
    sourceUrl: 'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya259.html',
  ),
  VariantExplorerItem(
    id: 'preview-al-baqarah-2-222-yathurna',
    variantCode: 'PREVIEW-004',
    surahNumber: 2,
    ayahNumber: 222,
    readingForms: [
      'حَتَّىٰ يَطْهُرْنَ',
      'حَتَّىٰ يَطَّهَّرْنَ',
    ],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف في تخفيف الفعل وتشديده، مع توجيه الطبري لكل قراءة وبيانه للإدغام في الصيغة المشددة.',
    descriptionEn:
        'A light versus intensified verbal form. Al-Tabari discusses the distinct explanations and the assimilation underlying the intensified form.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن جرير الطبري، جامع البيان عن تأويل آي القرآن، تفسير سورة البقرة، الآية ٢٢٢.',
    sourceUrl: 'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya222.html',
  ),
  VariantExplorerItem(
    id: 'preview-al-imran-3-146-qatala',
    variantCode: 'PREVIEW-005',
    surahNumber: 3,
    ayahNumber: 146,
    readingForms: [
      'قَاتَلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ',
      'قُتِلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ',
    ],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف بين الفعل المبني للفاعل والفعل المبني للمفعول، وله توجيهان في سياق ثبات أتباع الأنبياء.',
    descriptionEn:
        'An active/passive verbal contrast. Al-Tabari records two grammatical and contextual explanations concerning the steadfastness of a prophet’s followers.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن جرير الطبري، جامع البيان عن تأويل آي القرآن، تفسير سورة آل عمران، الآية ١٤٦، ج٧، ص ٢٦٤ وما بعدها.',
    sourceUrl: 'https://quran.ksu.edu.sa/tafseer/tabary/sura3-aya146.html',
  ),

  VariantExplorerItem(
    id: 'preview-al-baqarah-2-125-ittakhidhu',
    variantCode: 'PREVIEW-006',
    surahNumber: 2,
    ayahNumber: 125,
    readingForms: [
      'وَاتَّخِذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
      'وَاتَّخَذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
    ],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف بين صيغة الأمر وصيغة الخبر، مع اختلاف توجيه العطف في قراءة الخبر.',
    descriptionEn:
        'An imperative versus indicative form, with different syntactic explanations for how the indicative reading connects to its context.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن جرير الطبري، جامع البيان عن تأويل آي القرآن، تفسير سورة البقرة، الآية ١٢٥.',
    sourceUrl: 'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya125.html',
  ),

  VariantExplorerItem(
    id: 'preview-al-baqarah-2-285-kutub',
    variantCode: 'PREVIEW-007',
    surahNumber: 2,
    ayahNumber: 285,
    readingForms: ['وَكُتُبِهِ وَرُسُلِهِ', 'وَكِتَابِهِ وَرُسُلِهِ'],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف بين الجمع والإفراد في لفظ الكتاب، مع توجيهين في المراد من الإفراد.',
    descriptionEn:
        'A plural versus singular form of “Book,” with more than one explanation recorded for the singular.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن محمد ابن الجزري، النشر في القراءات العشر، ج٢، ص ٢٣٧؛ محمد بن جرير الطبري، جامع البيان، تفسير البقرة، الآية ٢٨٥.',
    sourceUrl: 'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya285.html',
  ),

  VariantExplorerItem(
    id: 'preview-al-baqarah-2-184-miskin',
    variantCode: 'PREVIEW-008',
    surahNumber: 2,
    ayahNumber: 184,
    readingForms: [
      'فِدْيَةُ طَعَامِ مَسَاكِينَ',
      'فِدْيَةٌ طَعَامُ مَسَاكِينَ',
      'فِدْيَةٌ طَعَامُ مِسْكِينٍ',
    ],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف في إضافة الفدية إلى الطعام، وفي إفراد المسكين وجمعه، مع توجيهات نحوية ودلالية نقلها الطبري.',
    descriptionEn:
        'The readings differ in the grammatical construction of “fidya” and “food,” and in the singular or plural form of “needy person.” Al-Tabari preserves distinct explanations for the number forms.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن محمد ابن الجزري، النشر في القراءات العشر، ج٢، فرش سورة البقرة، الآية ١٨٤؛ محمد بن جرير الطبري، جامع البيان، تفسير البقرة، الآية ١٨٤.',
    sourceUrl:
        'https://khzanah.com/books/22642?pageIndex=882',
  ),


  VariantExplorerItem(
    id: 'preview-al-baqarah-2-132-awsa',
    variantCode: 'PREVIEW-009',
    surahNumber: 2,
    ayahNumber: 132,
    readingForms: [
      'وَأَوْصَىٰ بِهَا إِبْرَاهِيمُ بَنِيهِ',
      'وَوَصَّىٰ بِهَا إِبْرَاهِيمُ بَنِيهِ',
    ],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف صرفي بين «أَوْصَى» و«وَصَّى»، مع نقل البغوي أنهما لغتان في معنى الوصية.',
    descriptionEn:
        'A morphological difference between Form IV أَوْصَى and Form II وَصَّى. Al-Baghawi describes them as two linguistic forms with the same meaning.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن محمد ابن الجزري، النشر في القراءات العشر، ج٢، فرش سورة البقرة، الآية ١٣٢؛ الحسين بن مسعود البغوي، معالم التنزيل، تفسير البقرة، الآية ١٣٢.',
    sourceUrl:
        'https://quranpedia.app/uloom/nashr/sura2-aya132.html',
  ),

  VariantExplorerItem(
    id: 'preview-an-nisa-4-94-fatabayyanu',
    variantCode: 'PREVIEW-010',
    surahNumber: 4,
    ayahNumber: 94,
    readingForms: ['فَتَبَيَّنُوا', 'فَتَثَبَّتُوا'],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف بين التبيّن والتثبّت، ويتكرر في موضعين من النساء وموضع الحجرات؛ وقد بيّن الطبري تقارب المعنيين حتى جعلهما بمعنى واحد.',
    descriptionEn:
        'A contrast between ascertaining and exercising caution, occurring at two locations in Al-Nisaʾ and one in Al-Hujurat. Al-Tabari explains their lexical distinction, then explicitly treats the readings as convergent in meaning.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن محمد ابن الجزري، النشر في القراءات العشر، ج٢، فرش سورة النساء، النساء ٤:٩٤ (موضعان) والحجرات ٤٩:٦؛ محمد بن جرير الطبري، جامع البيان، تفسير النساء، الآية ٩٤.',
    sourceUrl:
        'https://www.islamweb.org/ar/library/content/70/233/سورة-النساء',
  ),

  VariantExplorerItem(
    id: 'preview-an-nisa-4-43-lamastum',
    variantCode: 'PREVIEW-011',
    surahNumber: 4,
    ayahNumber: 43,
    readingForms: ['أَوْ لَامَسْتُمُ النِّسَاءَ', 'أَوْ لَمَسْتُمُ النِّسَاءَ'],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف بإثبات الألف وحذفها في صيغة الفعل، وقد عدّ الطبري القراءتين متقاربتَي المعنى.',
    descriptionEn:
        'A Form III / Form I morphological contrast. Al-Tabari explicitly describes the two readings as close in meaning; the separate exegetical debate over al-lams is not settled by the form alone.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن محمد ابن الجزري، النشر في القراءات العشر، ج٢، ص٢٥٠؛ محمد بن جرير الطبري، جامع البيان، تفسير النساء، الآية ٤٣.',
    sourceUrl:
        'https://khzanah.com/books/22642?pageIndex=676',
  ),

  VariantExplorerItem(
    id: 'preview-al-baqarah-2-9-yakhdaun',
    variantCode: 'PREVIEW-012',
    surahNumber: 2,
    ayahNumber: 9,
    readingForms: [
      'وَمَا يَخْدَعُونَ إِلَّا أَنْفُسَهُمْ',
      'وَمَا يُخَادِعُونَ إِلَّا أَنْفُسَهُمْ',
    ],
    hasMeaningInsights: true,
    descriptionAr:
        'اختلاف صرفي بين الفعل الثلاثي «يَخْدَعُونَ» وصيغة المفاعلة «يُخَادِعُونَ»، مع نقل توجيه الطبري وترجيحه التفسيري دون تعميمه على حكم القراءات.',
    descriptionEn:
        'A Form I / Form III morphological contrast. Al-Tabari argues for the Form I reading in his tafsir; that is his exegetical preference, not a judgment against the canonical status of the other reading.',
    isDevelopmentPreview: true,
    sourceCitation:
        'محمد بن محمد ابن الجزري، النشر في القراءات العشر، ج٢، ص ٢٠٧؛ محمد بن جرير الطبري، جامع البيان، تفسير البقرة، الآية ٩.',
    sourceUrl:
        'https://najafdesertlibrary.com/book/النشر-في-القراءات-العشر/v/2/p/207',
  ),
];
