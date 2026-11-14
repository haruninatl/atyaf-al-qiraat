import '../../explorer/data/variant_explorer_repository.dart';
import 'variant_detail_repository.dart';

/// Source-traceable development material for the Al-Fatihah 1:4 example.
///
/// These records exist only in memory for UI review. They are not part of an
/// approved production dataset and are never written to the scholarly database.
VariantDetail buildDevelopmentVariantDetailPreview(VariantExplorerItem item) {
  if (item.id != 'preview-al-fatihah-1-4-malik') {
    return VariantDetail.fromExplorerItem(item);
  }
  const mabsoot = ScholarlyReferenceDetail(
    id: 'preview-reference-mabsoot-82',
    titleAr: 'الْمَبْسُوطُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Mabsut fi al-Qira’at al-‘Ashr',
    authorAr: 'أَحْمَدُ بْنُ الْحُسَيْنِ بْنِ مِهْرَانَ النَّيْسَابُورِيُّ',
    edition: 'تحقيق سبيع حمزة حاكيمي',
    publisher: 'مجمع اللغة العربية بدمشق',
    publicationYear: '١٩٨١م',
    page: '٨٢',
    sourceLocator: 'https://www.islamarchive.cc/ketab_content/4114/p-82',
    quotationAr:
        'قرأ أبو جعفر ونافع وابن كثير وأبو عمرو وابن عامر وحمزة: {مَلِكِ} بغير ألف.',
    quotationEn:
        'Ibn Mihran records Abu Ja‘far, Nafi‘, Ibn Kathir, Abu ‘Amr, Ibn ‘Amir, and Hamzah with مَلِكِ without an alif.',
  );

  const nashr = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-107',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '١',
    page: '١٠٧',
    sourceLocator:
        'https://islamweb.net/ar/library/content/70/25/قراءة-نافع',
    quotationAr:
        'رواية ورش، طريق الأزرق عنه.',
    quotationEn:
        'Ibn al-Jazari identifies the route of al-Azraq from Warsh in the transmission section for Nafi‘.',
  );

  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-fatihah-4',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    sourceLocator: 'تفسير سورة الفاتحة، الآية ٤',
    quotationAr:
        'لا مَلِكَ إلا وهو مالك، وقد يكون المالكُ لا مَلِكًا.',
    quotationEn:
        'Al-Tabari distinguishes the two expressions: every king is an owner, while an owner is not necessarily a king.',
  );

  const meaningClaim = ScholarlyClaimDetail(
    id: 'preview-claim-tabari-meaning',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-tabari-malik',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'يُفَرِّقُ الطَّبَرِيُّ بَيْنَ الْمُلْكِ وَالْمِلْكِ، وَيَذْكُرُ أَنَّ الْمُلْكَ يَتَضَمَّنُ الْمِلْكَ، وَلَيْسَ كُلُّ مَالِكٍ مَلِكًا.',
    textEn:
        'Al-Tabari distinguishes sovereignty (al-mulk) from ownership (al-milk): kingship entails ownership, but ownership does not necessarily entail kingship.',
    references: [tabari],
  );

  const readingClaim = ScholarlyClaimDetail(
    id: 'preview-claim-reading-malik',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-malik',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ نافعٌ مَلِكِ يَوْمِ الدِّينِ بغير ألف، كما نصَّ ابنُ مِهْران.',
    textEn:
        'Ibn Mihran explicitly includes Nafi‘ among those attributed the form مَلِكِ without an alif.',
    references: [mabsoot],
  );

  const transmissionClaim = ScholarlyClaimDetail(
    id: 'preview-claim-warsh-azraq-route',
    claimType: 'transmission_route',
    subjectId: 'preview-association-nafi-warsh-azraq',
    subjectLabel: 'Transmission',
    verificationStatus: 'unreviewed',
    textAr: 'وَرْشٌ عن نافعٍ من طريق الأزرق.',
    textEn:
        'The displayed transmission chain is Nafi‘ → Warsh → al-Azraq; the route is documented in Ibn al-Jazari’s transmission section.',
    references: [nashr],
  );

  const meaningInsight = MeaningInsightDetail(
    id: 'preview-insight-tabari-malik',
    type: 'tafsir_implication',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'في تفسير هذه الآية، يشرح الطبري الفرق بين الْمُلْكِ والْمِلْكِ: فقراءةُ مَلِكِ تُبرز معنى السلطان والتدبير، وقراءةُ مَالِكِ تُبرز معنى الاختصاص والملكية. وهذا عرضٌ لبحث الطبري التفسيري، لا دعوى بأن كل اختلاف قرائي يلزم أن ينتج معنى مستقلًّا.',
    explanationEn:
        'In his discussion of this verse, al-Tabari distinguishes sovereignty and dominion (al-mulk) from possession and ownership (al-milk). The two forms therefore carry related but distinguishable lexical emphases in his explanation. This is an attributed tafsir discussion, not a claim that every qira’ah difference necessarily produces a separate meaning. Al-Tabari’s stated preference for مَلِكِ is his exegetical judgment; it does not negate the canonical status of the other reading.',
    claims: [meaningClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr: 'مَالِكِ يَوْمِ الدِّينِ',
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-malik',
        textAr: 'مَلِكِ يَوْمِ الدِّينِ',
        description: 'Without an alif after the mīm.',
        transmissions: [
          TransmissionDetail(
            associationId: 'preview-association-nafi-warsh-azraq',
            qariNameAr: 'نَافِعٌ',
            qariNameEn: 'Nafi‘',
            riwayahNameAr: 'وَرْشٌ',
            riwayahNameEn: 'Warsh',
            tariqNameAr: 'طَرِيقُ الْأَزْرَقِ',
            tariqNameEn: 'Tariq al-Azraq',
          ),
        ],
      ),
      VariantReadingDetail(
        id: 'preview-reading-maalik',
        textAr: 'مَالِكِ يَوْمِ الدِّينِ',
        description: 'With an alif after the mīm.',
        transmissions: [],
      ),
    ],
    insights: [meaningInsight],
    rules: const [],
    claims: [readingClaim, transmissionClaim, meaningClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}
