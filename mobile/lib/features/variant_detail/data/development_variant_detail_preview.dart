import '../../explorer/data/variant_explorer_repository.dart';
import 'variant_detail_repository.dart';

/// Source-traceable development material for the Al-Fatihah 1:4 example.
///
/// These records exist only in memory for UI review. They are not part of an
/// approved production dataset and are never written to the scholarly database.
VariantDetail buildDevelopmentVariantDetailPreview(VariantExplorerItem item) {
  if (item.id == 'preview-al-baqarah-2-9-yakhdaun') {
    return _buildAlBaqarahYakhdaunPreview(item);
  }
  if (item.id == 'preview-an-nisa-4-43-lamastum') {
    return _buildAnNisaLamastumPreview(item);
  }
  if (item.id == 'preview-an-nisa-4-94-fatabayyanu') {
    return _buildAnNisaFatabayyanuPreview(item);
  }
  if (item.id == 'preview-al-baqarah-2-132-awsa') {
    return _buildAlBaqarahAwsaPreview(item);
  }
  if (item.id == 'preview-al-baqarah-2-184-miskin') {
    return _buildAlBaqarahMiskinPreview(item);
  }
  if (item.id == 'preview-al-baqarah-2-285-kutub') {
    return _buildAlBaqarahKutubPreview(item);
  }
  if (item.id == 'preview-al-baqarah-2-125-ittakhidhu') {
    return _buildAlBaqarahIttakhidhuPreview(item);
  }
  if (item.id == 'preview-al-baqarah-2-222-yathurna') {
    return _buildAlBaqarahYathurnaPreview(item);
  }
  if (item.id == 'preview-al-baqarah-2-259-nunshiru') {
    return _buildAlBaqarahNunshiruPreview(item);
  }
  if (item.id == 'preview-al-imran-3-146-qatala') {
    return _buildAlImranQatalaPreview(item);
  }
  if (item.id == 'preview-al-fatihah-1-6-sirat') {
    return _buildAlFatihahSiratPreview(item);
  }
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

  const qalunRoute = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-qalun-abu-nashit-99',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '١',
    page: '٩٩',
    citationDetail: 'باب أسانيد قراءة نافع من روايتي قالون وورش',
    sourceLocator:
        'https://www.islamweb.net/ar/library/content/70/23/قراءة-نافع',
    quotationAr:
        'أما قراءة نافع من روايتي قالون وورش عنه، رواية قالون طريق أبي نشيط عن قالون من طريق ابن بويان.',
    quotationEn:
        'In the section on Nafi‘, Ibn al-Jazari identifies Qalun as one of Nafi‘’s two transmitters and records the route of Abu Nashit through Ibn Buwyan.',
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

  const qalunTransmissionClaim = ScholarlyClaimDetail(
    id: 'preview-claim-qalun-abu-nashit-route',
    claimType: 'transmission_route',
    subjectId: 'preview-association-nafi-qalun-abu-nashit',
    subjectLabel: 'Transmission',
    verificationStatus: 'unreviewed',
    textAr:
        'قِرَاءَةُ نَافِعٍ مِنْ رِوَايَةِ قَالُونَ، مِنْ طَرِيقِ أَبِي نَشِيطٍ، مِنْ طَرِيقِ ابْنِ بُوَيَانَ.',
    textEn:
        'Ibn al-Jazari records Qalun under Nafi‘ and identifies the Abu Nashit route through Ibn Buwyan.',
    references: [qalunRoute],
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
          TransmissionDetail(
            associationId: 'preview-association-nafi-qalun-abu-nashit',
            qariNameAr: 'نَافِعٌ',
            qariNameEn: 'Nafi‘',
            riwayahNameAr: 'قَالُونٌ',
            riwayahNameEn: 'Qalun',
            tariqNameAr: 'طَرِيقُ أَبِي نَشِيطٍ',
            tariqNameEn: 'Tariq Abi Nashit (through Ibn Buwyan)',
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
    claims: [
      readingClaim,
      transmissionClaim,
      qalunTransmissionClaim,
      meaningClaim,
    ],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}


VariantDetail _buildAlFatihahSiratPreview(VariantExplorerItem item) {
  const attributionReference = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-sirat-attribution',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '١',
    citationDetail: 'ذكر اختلافهم في سورة أم القرآن',
    sourceLocator:
        'https://ar.wikisource.org/wiki/النشر_في_القراءات_العشر/الجزء_الأول',
    quotationAr:
        'واختلفوا في: الصراط، وصراط. فرواه رويس حيث وقع وكيف أتى بالسين.',
    quotationEn:
        'Ibn al-Jazari records Ruways with the sīn realization wherever the word occurs.',
  );

  const linguisticReference = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-sirat-linguistic',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '١',
    citationDetail: 'مقدمة المؤلف: تقسيم وجوه اختلاف القراءات',
    sourceLocator:
        'https://ar.wikisource.org/wiki/النشر_في_القراءات_العشر/الجزء_الأول',
    quotationAr:
        'فأما الأول فكالاختلاف في (الصراط، وعليهم، ويؤده، والقدس، ويحسب) ونحو ذلك مما يطلق عليه أنه لغات فقط.',
    quotationEn:
        'Ibn al-Jazari places differences such as الصراط among variations described as linguistic forms.',
  );

  const attributionClaim = ScholarlyClaimDetail(
    id: 'preview-claim-ruways-sirat',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-sirat',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'واختلفوا في: الصراط، وصراط. فرواه رويس حيث وقع وكيف أتى بالسين.',
    textEn:
        'Ibn al-Jazari records Ruways with the sīn realization wherever the word occurs.',
    references: [attributionReference],  );

  const linguisticClaim = ScholarlyClaimDetail(
    id: 'preview-claim-sirat-linguistic',
    claimType: 'linguistic_analysis',
    subjectId: 'preview-insight-sirat-linguistic',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'يُصَنِّفُ ابْنُ الْجَزَرِيِّ اخْتِلَافَ «الصِّرَاطِ» وَ«السِّرَاطِ» ضِمْنَ الِاخْتِلَافِ الَّذِي يَرْجِعُ إِلَى اللُّغَاتِ.',
    textEn:
        'Ibn al-Jazari classifies the ṣād/sīn variation in الصراط as linguistic variation.',
    references: [linguisticReference],
  );

  const linguisticInsight = MeaningInsightDetail(
    id: 'preview-insight-sirat-linguistic',
    type: 'linguistic_observation',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'يُصَنِّفُ ابْنُ الْجَزَرِيِّ اخْتِلَافَ «الصِّرَاطِ» وَ«السِّرَاطِ» ضِمْنَ الِاخْتِلَافِ الَّذِي يَرْجِعُ إِلَى اللُّغَاتِ. وَالْفَرْقُ هُنَا صَوْتِيٌّ فِي أَدَاءِ الْحَرْفِ، وَلَا يَثْبُتُ مِنْ هَذَا النَّقْلِ مَعْنًى تَفْسِيرِيٌّ مُسْتَقِلٌّ.',
    explanationEn:
        'Ibn al-Jazari places the variation in الصراط among differences attributable to linguistic forms. Here the contrast is phonetic (ṣād versus sīn); this source does not establish a distinct semantic or tafsīr implication.',
    claims: [linguisticClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-sirat-sad',
        textAr: 'الصِّرَاطَ الْمُسْتَقِيمَ',
        description:
            'Ṣād realization; shown as a phonetic reading comparison.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-sirat',
        textAr: 'السِّرَاطَ الْمُسْتَقِيمَ',
        description:
            'Sīn realization; this comparison does not assert a different Uthmani rasm.',
        transmissions: [],
      ),
    ],
    insights: [linguisticInsight],
    rules: const [],
    claims: [attributionClaim, linguisticClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}


VariantDetail _buildAlBaqarahNunshiruPreview(VariantExplorerItem item) {
  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-baqarah-259',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    citationDetail:
        'تفسير سورة البقرة، الآية ٢٥٩، القول في تأويل قوله: {وانظر إلى العظام كيف ننشزها}',
    sourceLocator:
        'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya259.html',
    quotationAr:
        'فمعنى قوله {وانظر إلى العظام كيف ننشزها} في قراءة من قرأ ذلك بالزاي: كيف نرفعها من أماكنها من الأرض فنردها إلى أماكنها من الجسم.\\n'
        'وقرأ ذلك آخرون: «وانظر إلى العظام كيف ننشرها» ... بمعنى: وانظر إلى العظام كيف نحييها ثم نكسوها لحما.',
    quotationEn:
        'Al-Tabari explains the zāy reading as raising the bones from their places in the earth and returning them to their places in the body. He explains the rāʾ reading as bringing the bones to life and then clothing them with flesh.',
  );

  const zayClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-259-zay',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-nunshizu',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري أن قراءة «نُنْشِزُهَا» بالزاي هي قراءة عامة قراء الكوفيين.',
    textEn:
        'Al-Tabari records the zāy form, نُنْشِزُهَا, as the reading of the generality of the Kufan readers.',
    references: [tabari],
  );

  const raClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-259-ra',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-nunshiru',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري أن قراءة «نُنْشِرُهَا» بالراء هي قراءة عامة قراء أهل المدينة.',
    textEn:
        'Al-Tabari records the rāʾ form, نُنْشِرُهَا, as the reading of the generality of the Medinan readers.',
    references: [tabari],
  );

  const meaningClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-259-tafsir',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-baqarah-259-tafsir',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'يفسر الطبري قراءة الزاي برفع العظام وردِّها إلى مواضعها في الجسم، وقراءة الراء بإحيائها ثم كسوتها لحما.',
    textEn:
        'Al-Tabari explains the zāy reading through raising and reassembling the bones, and the rāʾ reading through reviving them and then clothing them with flesh.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-baqarah-259-tafsir',
    type: 'tafsir_implication',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'في توجيه الطبري، تُبرز قراءة «نُنْشِزُهَا» معنى رفع العظام وردِّ بعضها إلى مواضعه وتركيبها، وتُبرز قراءة «نُنْشِرُهَا» معنى إحيائها ثم كسوتها لحما. وهما وصفان متكاملان لمشهد الإحياء، لا معنيان متناقضان. وهذا تلخيص تعليمي منسوب إلى شرح الطبري، وحالته غير مراجعة.',
    explanationEn:
        'In al-Tabari’s explanation, نُنْشِزُهَا highlights raising the bones and reassembling them in their bodily places, while نُنْشِرُهَا highlights bringing them to life and then clothing them with flesh. These are complementary descriptions of the revival, not contradictory meanings. This is an educational summary of al-Tabari’s discussion and remains unreviewed.',
    claims: [meaningClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'وَانْظُرْ إِلَى الْعِظَامِ كَيْفَ نُنْشِزُهَا ثُمَّ نَكْسُوهَا لَحْمًا',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-nunshiru',
        textAr: 'كَيْفَ نُنْشِرُهَا',
        description: 'Rāʾ form: from الإِنْشَار, bringing the dead to life.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-nunshizu',
        textAr: 'كَيْفَ نُنْشِزُهَا',
        description: 'Zāy form: from النَّشْز, raising and reassembling.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [zayClaim, raClaim, meaningClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}


VariantDetail _buildAlBaqarahYathurnaPreview(VariantExplorerItem item) {
  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-baqarah-222',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    citationDetail:
        'تفسير سورة البقرة، الآية ٢٢٢، القول في تأويل قوله: {ولا تقربوهن حتى يطهرن}',
    sourceLocator:
        'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya222.html',
    quotationAr:
        'وأما الذين قرءوه بتشديد "الهاء" وفتحها، فإنهم عنوا به: حتى يغتسلن بالماء. وشددوا "الطاء" لأنهم قالوا: معنى الكلمة: حتى يتطهَّرْنَ، أدغمت "التاء" في "الطاء" لتقارب مخرجيهما.',
    quotationEn:
        'Al-Tabari explains the intensified form as “until they wash,” deriving it from يَتَطَهَّرْنَ with assimilation of the tāʾ into the ṭāʾ.',
  );

  const lightReadingClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-222-light',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-yathurna',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري أن بعض القراء قرؤوا «حَتَّى يَطْهُرْنَ» بتخفيف الهاء وضمها.',
    textEn:
        'Al-Tabari records a group of readers with the light form يَطْهُرْنَ, with a ḍamma on the hāʾ and no gemination.',
    references: [tabari],
  );

  const intensifiedReadingClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-222-intensified',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-yattahharna',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'وذكر الطبري أن آخرين قرؤوا بتشديد الطاء والهاء وفتحها، ووجَّهها بمعنى الاغتسال.',
    textEn:
        'Al-Tabari records another group with the intensified form and explains it as washing with water. This source passage does not name individual readers.',
    references: [tabari],  );

  const morphologyClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-222-morphology',
    claimType: 'linguistic_analysis',
    subjectId: 'preview-insight-baqarah-222',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'يذكر الطبري أن أصل القراءة المشددة «يَتَطَهَّرْنَ»، ثم أُدغمت التاء في الطاء لتقارب المخرجين.',
    textEn:
        'Al-Tabari explains the intensified form as deriving from يَتَطَهَّرْنَ, with the tāʾ assimilated into the ṭāʾ because of their proximity of articulation.',
    references: [tabari],
  );

  const tafsirClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-222-tafsir',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-baqarah-222',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'وجَّه الطبري القراءة المخففة بانقطاع دم الحيض، ووجَّه القراءة المشددة بالاغتسال بالماء، ثم صرَّح باختياره القراءة المشددة في تفسيره.',
    textEn:
        'Al-Tabari explains the light reading in relation to the cessation of menstrual bleeding and the intensified reading in relation to washing. He then explicitly states his preference for the intensified reading in his own exegesis.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-baqarah-222',
    type: 'tafsir_implication',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'يعرض الطبري توجيهين للقراءتين: فالمخففة «يَطْهُرْنَ» وجَّهها بانقطاع دم الحيض، والمشددة «يَطَّهَّرْنَ» وجَّهها بالاغتسال بالماء. ثم رجَّح الطبري القراءة المشددة في اختياره التفسيري. وهذا ترجيح الطبري نفسه، لا إجماعٌ منقول، ولا ينبغي الخلط بينه وبين حقيقة ثبوت القراءتين أو تحويله إلى حكم فقهي مستقل.',
    explanationEn:
        'Al-Tabari presents two explanations: he relates the light form يَطْهُرْنَ to the cessation of menstrual bleeding, and the intensified form يَطَّهَّرْنَ to washing with water. He then explicitly prefers the intensified reading in his own tafsir. That preference is al-Tabari’s exegetical judgment, not a reported consensus; it must also be kept distinct from the transmission status of the readings and from an independent legal ruling.',
    claims: [morphologyClaim, tafsirClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'وَلَا تَقْرَبُوهُنَّ حَتَّىٰ يَطْهُرْنَ فَإِذَا تَطَهَّرْنَ فَأْتُوهُنَّ',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-yathurna',
        textAr: 'حَتَّىٰ يَطْهُرْنَ',
        description:
            'The light form: ṭāʾ sākinah and hāʾ with ḍamma, as described by al-Tabari.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-yattahharna',
        textAr: 'حَتَّىٰ يَطَّهَّرْنَ',
        description:
            'The intensified form, explained by al-Tabari from يَتَطَهَّرْنَ with assimilation.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [
      lightReadingClaim,
      intensifiedReadingClaim,
      morphologyClaim,
      tafsirClaim,
    ],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}

VariantDetail _buildAlImranQatalaPreview(VariantExplorerItem item) {
  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-al-imran-146',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    volume: '٧',
    page: '٢٦٤–٢٦٨',
    citationDetail:
        'تفسير سورة آل عمران، الآية ١٤٦، القول في تأويل قوله: {قَاتَلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ}',
    sourceLocator:
        'https://quran.ksu.edu.sa/tafseer/tabary/sura3-aya146.html',
    quotationAr:
        'فقرأ ذلك جماعة من قرأة الحجاز والبصرة: (قُتِلَ)، بضم القاف.\\n'
        'وقرأه جماعة أخر بفتح "القاف" و"بالألف"، وهي قراءة جماعة من قرأة الحجاز والكوفة.',
    quotationEn:
        'Al-Tabari records the passive form قُتِلَ among a group of the readers of the Hijaz and Basra, and the active form قَاتَلَ among another group of the Hijaz and Kufa.',
  );

  const activeReadingClaim = ScholarlyClaimDetail(
    id: 'preview-claim-al-imran-146-active',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-al-imran-qatala',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري أن قراءة «قَاتَلَ» بالألف هي قراءة جماعة من قراء الحجاز والكوفة.',
    textEn:
        'Al-Tabari attributes the active form قَاتَلَ to a group of readers of the Hijaz and Kufa. The cited passage does not name individual readers.',
    references: [tabari],
  );

  const passiveReadingClaim = ScholarlyClaimDetail(
    id: 'preview-claim-al-imran-146-passive',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-al-imran-qutila',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري أن قراءة «قُتِلَ» بضم القاف هي قراءة جماعة من قراء الحجاز والبصرة.',
    textEn:
        'Al-Tabari attributes the passive form قُتِلَ to a group of readers of the Hijaz and Basra. The cited passage does not name individual readers.',
    references: [tabari],
  );

  const tafsirClaim = ScholarlyClaimDetail(
    id: 'preview-claim-al-imran-146-tafsir',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-al-imran-146',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'عرض الطبري توجيه قراءة «قَاتَلَ» وتوجيه قراءة «قُتِلَ»، ثم صرَّح بأن قراءة «قُتِلَ» أولى بالصواب عنده.',
    textEn:
        'Al-Tabari presents the explanations for both forms and explicitly states that, in his judgment, the passive reading قُتِلَ is preferable.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-al-imran-146',
    type: 'tafsir_implication',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'في توجيه قراءة «قَاتَلَ»، يكون المعنى أن النبي قاتل ومعه جماعات كثيرة من أتباعه؛ فيتجه نفي الوهن والضعف إلى من شاركوا في القتال. وأما قراءة «قُتِلَ»، فيوجّهها الطبري بأن النبي وبعض الربيين قُتلوا، وبقي آخرون لم يقتلوا فلم يهنوا ولم يضعفوا. ثم يختار الطبري قراءة «قُتِلَ» في تفسيره، رابطًا الآية بسياق أُحُد. وهذا ترجيح الطبري التفسيري، لا إجماع منقول، ولا يلغي ثبوت القراءة الأخرى.',
    explanationEn:
        'Al-Tabari explains the active form قَاتَلَ as describing a prophet who fought with many followers; the following statement that they did not lose heart then concerns those who took part and remained steadfast. For the passive form قُتِلَ, he explains that the prophet and some of the followers were killed, while those who remained did not lose heart or weaken. Al-Tabari prefers the passive reading in his own explanation and relates it to the context of Uhud. This is his exegetical preference, not a reported consensus, and it does not negate the other reading.',
    claims: [tafsirClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'وَكَأَيِّنْ مِنْ نَبِيٍّ قَاتَلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ فَمَا وَهَنُوا لِمَا أَصَابَهُمْ فِي سَبِيلِ اللَّهِ وَمَا ضَعُفُوا وَمَا اسْتَكَانُوا وَاللَّهُ يُحِبُّ الصَّابِرِينَ',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-al-imran-qatala',
        textAr: 'قَاتَلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ',
        description:
            'Active form: the prophet fought alongside many devoted followers.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-al-imran-qutila',
        textAr: 'قُتِلَ مَعَهُ رِبِّيُّونَ كَثِيرٌ',
        description:
            'Passive form: the prophet was killed, with many followers alongside him.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [activeReadingClaim, passiveReadingClaim, tafsirClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}


VariantDetail _buildAlBaqarahIttakhidhuPreview(VariantExplorerItem item) {
  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-baqarah-125',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    citationDetail:
        'تفسير سورة البقرة، الآية ١٢٥، القول في تأويل قوله: {واتخذوا من مقام إبراهيم مصلى}',
    sourceLocator:
        'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya125.html',
    quotationAr:
        'فقرأه بعضهم: «واتخذوا من مقام إبراهيم مصلى» بكسر الخاء، على وجه الأمر باتخاذه مصلى.\\n'
        'وقرأه بعض قرأة أهل المدينة والشام: (واتخذوا) بفتح الخاء على وجه الخبر.',
    quotationEn:
        'Al-Tabari records the kasrah form as an imperative, and the fatḥah form as an indicative statement read by some readers of Madinah and Syria.',
  );

  const imperativeClaim = ScholarlyClaimDetail(    id: 'preview-claim-baqarah-125-imperative',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-125-imperative',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري قراءة «وَاتَّخِذُوا» بكسر الخاء على وجه الأمر، ونسبها إلى عامة قراء الكوفة والبصرة وعامة قراء مكة وبعض قراء المدينة.',
    textEn:
        'Al-Tabari records وَاتَّخِذُوا with kasrah as an imperative, attributing it to the generality of readers of Kufa and Basra, the generality of readers of Makkah, and some readers of Madinah.',
    references: [tabari],
  );

  const indicativeClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-125-indicative',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-125-indicative',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري قراءة «وَاتَّخَذُوا» بفتح الخاء على وجه الخبر، ونسبها إلى بعض قراء المدينة والشام.',
    textEn:
        'Al-Tabari records وَاتَّخَذُوا with fatḥah as an indicative form, attributing it to some readers of Madinah and Syria.',
    references: [tabari],
  );

  const tafsirClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-125-syntax',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-baqarah-125',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري اختلاف النحويين في توجيه قراءة الخبر: أتعطف على جعل البيت مثابة، أم على معنى آخر مقدر في السياق؟',
    textEn:
        'Al-Tabari preserves differing grammatical explanations for the indicative reading: whether it is coordinated with the statement that God made the House a place of return, or connected to another understood clause in the context.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-baqarah-125',
    type: 'tafsir_implication',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'تُصاغ قراءة «وَاتَّخِذُوا» بكسر الخاء على أنها أمر باتخاذ مقام إبراهيم مصلّى. وأما قراءة «وَاتَّخَذُوا» بفتح الخاء فهي خبر، وقد حفظ الطبري اختلاف النحويين في وجه عطفها واتصالها بما قبلها. فالفرق هنا صرفي ونحوي: أمرٌ في الأولى وخبرٌ في الثانية، مع اختلاف في توجيه التركيب. ويرجّح الطبري قراءة الأمر في تفسيره مستندًا إلى الأخبار التي ساقها؛ وهذا ترجيحه التفسيري، لا نفيٌ لثبوت القراءة الأخرى.',
    explanationEn:
        'With kasrah, وَاتَّخِذُوا is an imperative: take the Station of Ibrahim as a place of prayer. With fatḥah, وَاتَّخَذُوا is indicative: they took it as a place of prayer. Al-Tabari preserves different grammatical explanations for how this indicative clause connects to the surrounding context. The contrast is morphological and syntactic—command versus report—with differing analyses of the sentence structure. Al-Tabari prefers the imperative reading in his tafsir, based on the reports he cites; this is his exegetical judgment, not a denial of the other reading.',
    claims: [tafsirClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'وَإِذْ جَعَلْنَا الْبَيْتَ مَثَابَةً لِلنَّاسِ وَأَمْنًا وَاتَّخِذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-baqarah-125-imperative',
        textAr: 'وَاتَّخِذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
        description: 'Kasrah on the khāʾ: imperative form.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-baqarah-125-indicative',
        textAr: 'وَاتَّخَذُوا مِنْ مَقَامِ إِبْرَاهِيمَ مُصَلًّى',
        description: 'Fatḥah on the khāʾ: indicative form.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [imperativeClaim, indicativeClaim, tafsirClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}

VariantDetail _buildAlBaqarahKutubPreview(VariantExplorerItem item) {
  const nashr = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-baqarah-285',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '٢',
    page: '٢٣٧',
    citationDetail: 'فرش سورة البقرة، الآية ٢٨٥',
    sourceLocator:
        'https://ar.wikisource.org/wiki/النشر_في_القراءات_العشر/الجزء_الثاني',
    quotationAr:
        'قرأ حمزة والكسائي وخلف: «وَكِتَابِهِ» على التوحيد، وقرأ الباقون على الجمع.',
    quotationEn:
        'Ibn al-Jazari attributes the singular وَكِتَابِهِ to Hamzah, al-Kisa’i, and Khalaf; the remaining readers have the plural وَكُتُبِهِ.',
  );

  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-baqarah-285',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    citationDetail:
        'تفسير سورة البقرة، الآية ٢٨٥، القول في تأويل قوله: «وكتبه»',
    sourceLocator:
        'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya285.html',
    quotationAr:
        'وقرأ ذلك عامة قرأة المدينة وبعض قرأة أهل العراق «وَكُتُبِهِ» على وجه جمع الكتاب.\n'
        'وقرأ ذلك جماعة من قرأة أهل الكوفة «وَكِتَابِهِ»، بمعنى ... وبالقرآن الذي أنزله على نبيه محمد صلى الله عليه وسلم.\n'
        'وقد روي عن ابن عباس أنه كان يقرأ ذلك «وَكِتَابِهِ»، ويقول: الكتاب أكثر من الكتب.',
    quotationEn:
        'Al-Tabari records the plural as referring to all the revealed Books. He explains the singular as referring to the Qur’an, while also preserving Ibn ‘Abbas’s explanation of the singular as a generic collective.',
  );

  const pluralClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-285-plural',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-285-plural',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'نسب ابن الجزري قراءة «وَكُتُبِهِ» بالجمع إلى باقي القراء بعد استثناء حمزة والكسائي وخلف.',
    textEn:
        'Ibn al-Jazari attributes the plural وَكُتُبِهِ to the remaining canonical readers, after naming the three readers of the singular form.',
    references: [nashr],
  );

  const singularClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-285-singular',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-285-singular',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ حمزة والكسائي وخلف «وَكِتَابِهِ» بالإفراد، كما نقل ابن الجزري.',
    textEn:
        'Ibn al-Jazari names Hamzah, al-Kisa’i, and Khalaf as reading the singular وَكِتَابِهِ.',
    references: [nashr],
  );

  const tafsirClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-285-tafsir',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-baqarah-285',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر الطبري أن الجمع يتناول جميع الكتب المنزلة، وفسر الإفراد بالقرآن في توجيه، ثم نقل عن ابن عباس حمل المفرد على اسم الجنس، وصرح باختياره الجمع لمناسبة ما قبله وما بعده.',
    textEn:
        'Al-Tabari explains the plural as encompassing all revealed Books. He explains the singular as the Qur’an in one interpretation, but also preserves Ibn ‘Abbas’s generic-singular explanation. Al-Tabari states his own preference for the plural because it matches the surrounding plural forms.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-baqarah-285',
    type: 'tafsir_implication',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'تُبرز قراءة الجمع «وَكُتُبِهِ» الإيمان بجميع الكتب التي أنزلها الله على رسله. وأما قراءة الإفراد «وَكِتَابِهِ»، فقد وجَّهها الطبري بالقرآن في تفسير، ونقل عن ابن عباس توجيهها على إرادة جنس الكتاب، فيشمل المعنى الكتب كلها. ثم فضّل الطبري لفظ الجمع لمناسبة «مَلَائِكَتِهِ» قبله و«رُسُلِهِ» بعده. فليس من الدقة حصر معنى الإفراد في القرآن وحده دون ذكر توجيه اسم الجنس، كما أن ترجيح الطبري لا يغيّر ثبوت القراءة الأخرى.',
    explanationEn:
        'The plural وَكُتُبِهِ naturally expresses belief in all the Books revealed to God’s messengers. Al-Tabari explains the singular وَكِتَابِهِ as the Qur’an in one interpretation, but he also preserves Ibn ‘Abbas’s explanation that the singular can function generically and encompass the class of revealed Books. Al-Tabari prefers the plural because it matches the surrounding plural forms “His angels” and “His messengers.” The singular should therefore not be reduced to only one interpretation, and al-Tabari’s preference does not negate the canonical status of either reading.',
    claims: [tafsirClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِنْ رُسُلِهِ',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-baqarah-285-plural',
        textAr: 'وَكُتُبِهِ',
        description: 'Plural form: His Books.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-baqarah-285-singular',
        textAr: 'وَكِتَابِهِ',
        description: 'Singular form: His Book.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [pluralClaim, singularClaim, tafsirClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}

VariantDetail _buildAlBaqarahMiskinPreview(VariantExplorerItem item) {
  const nashr = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-baqarah-184',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '٢',
    citationDetail: 'فرش سورة البقرة، الآية ١٨٤',
    sourceLocator:
        'https://ar.wikisource.org/wiki/النشر_في_القراءات_العشر/الجزء_الثاني',
    quotationAr:
        'واختلفوا في (فدية طعام) فقرأ المدنيان وابن ذكوان (فدية) بغير تنوين (طعام) بالخفض وقرأ الباقون بالتنوين والرفع.\\n'
        'واختلفوا في (مساكين) فقرأ المدنيان وابن عامر على الجمع وقرأ الباقون (مسكين) على الإفراد.',
    quotationEn:
        'Ibn al-Jazari records the genitive, construct form without tanwin for the two Medinan readers and Ibn Dhakwan; the remaining readers have tanwin and nominative “food.” For the noun number, the two Medinan readers and Ibn ‘Amir read the plural, while the remaining readers read the singular.',
  );

  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-baqarah-184',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    citationDetail: 'تفسير سورة البقرة، الآية ١٨٤',
    sourceLocator:
        'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya184.html',
    quotationAr:
        'فقرأه بعضهم بتوحيد المسكين، بمعنى: ... طعام مسكين واحد لكل يوم أفطره.\\n'
        'وقرأه آخرون بجمع المساكين: ... فدية طعام مساكين عن الشهر إذا أفطر الشهر كله.',
    quotationEn:
        'Al-Tabari explains the singular as one needy person for each day missed, and the plural as food for needy people for the month when the entire month is missed.',
  );

  const idafaClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-184-idafa',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-184-idafa',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'نص ابن الجزري على أن المدنيين وابن ذكوان قرؤوا «فِدْيَةُ طَعَامِ» بغير تنوين في فدية، وبخفض طعام على الإضافة.',
    textEn:
        'Ibn al-Jazari attributes the construct form فِدْيَةُ طَعَامِ—without tanwin on fidya and with the genitive form of ṭaʿām—to the two Medinan readers and Ibn Dhakwan.',
    references: [nashr],
  );

  const tanwinClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-184-tanwin',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-184-tanwin',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر ابن الجزري أن باقي القراء يقرؤون «فِدْيَةٌ طَعَامُ» بالتنوين والرفع.',
    textEn:
        'Ibn al-Jazari records the remaining readers with tanwin on فِدْيَةٌ and the nominative طَعَامُ.',
    references: [nashr],
  );

  const numberClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-184-number',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-184-number',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ المدنيان وابن عامر «مَسَاكِينَ» بالجمع، وقرأ الباقون «مِسْكِينٍ» بالإفراد، كما نقل ابن الجزري.',
    textEn:
        'Ibn al-Jazari attributes the plural مَسَاكِينَ to the two Medinan readers and Ibn ‘Amir, and the singular مِسْكِينٍ to the remaining readers.',
    references: [nashr],
  );

  const tafsirClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-184-tafsir',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-baqarah-184',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'فسر الطبري الإفراد بإطعام مسكين عن كل يوم، والجمع بإطعام المساكين عن الشهر كله، ثم صرح بأن الإفراد أعجب إليه لأنه يبين حكم اليوم الواحد.',
    textEn:
        'Al-Tabari explains the singular as feeding one needy person for each day missed, and the plural as feeding needy people for the whole month when it is all missed. He explicitly prefers the singular because it makes the rule for one missed day clear.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-baqarah-184',
    type: 'tafsir_implication',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'يفسر الطبري قراءة «مِسْكِينٍ» بالإفراد على أن الفدية طعام مسكين واحد عن كل يوم يُفطره، ويفسر «مَسَاكِينَ» بالجمع في سياق من أفطر الشهر كله. ثم يصرح بأن قراءة الإفراد أعجب إليه؛ لأنها تبين حكم اليوم الواحد، ومنه يُعرف حكم مجموع الأيام. هذا توجيه الطبري التفسيري للعدد، وليس تقريرًا بأن صيغة الجمع تنشئ حكمًا فقهيًا مختلفًا أو أنها تنفي القراءة الأخرى. كما أن اختلاف إضافة «فدية» إلى «طعام» والتنوين والرفع مسألة نحوية يشرحها الطبري على حدة.',
    explanationEn:
        'Al-Tabari explains the singular مِسْكِينٍ as one needy person for each day missed, and the plural مَسَاكِينَ in the context of someone who misses the entire month. He then states that the singular is preferable to him because explaining the case of one day allows the reader to understand the total. This is al-Tabari’s exegetical explanation of grammatical number; it should not be turned into a claim that the plural establishes a different legal ruling or negates the other reading. He separately discusses the grammatical contrast between the construct form فِدْيَةُ طَعَامِ and the tanwin/nominative form فِدْيَةٌ طَعَامُ.',
    claims: [tafsirClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'وَعَلَى الَّذِينَ يُطِيقُونَهُ فِدْيَةٌ طَعَامُ مِسْكِينٍ فَمَنْ تَطَوَّعَ خَيْرًا فَهُوَ خَيْرٌ لَهُ',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-baqarah-184-idafa',
        textAr: 'فِدْيَةُ طَعَامِ مَسَاكِينَ',
        description:
            'Construct form (iḍāfah) with the plural noun: the two Medinan readers and Ibn Dhakwan.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-baqarah-184-tanwin',
        textAr: 'فِدْيَةٌ طَعَامُ مَسَاكِينَ',
        description:
            'Tanwin and nominative ṭaʿām with the plural noun. Ibn al-Jazari records the grammatical construction and noun number separately; this displayed form combines those features without adding a new transmitter attribution.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-baqarah-184-number',
        textAr: 'فِدْيَةٌ طَعَامُ مِسْكِينٍ',
        description:
            'Tanwin and nominative ṭaʿām with the singular noun: the remaining readers.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [idafaClaim, tanwinClaim, numberClaim, tafsirClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}


VariantDetail _buildAlBaqarahAwsaPreview(VariantExplorerItem item) {
  const nashr = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-baqarah-132',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '٢',
    page: '٢٢٣',
    citationDetail: 'فرش سورة البقرة، الآية ١٣٢',
    sourceLocator:
        'https://www.islamweb.org/ar/library/content/70/229/ذكر-اختلافهم-في-سورة-البقرة',
    quotationAr:
        'قرأ المدنيان، وابن عامر «وَأَوْصَى» بهمزة مفتوحة صورتها ألفًا بين الواوين مع تخفيف الصاد، وقرأ الباقون بتشديد الصاد من غير همزة بين الواوين.',
    quotationEn:
        'Ibn al-Jazari attributes وَأَوْصَى, with hamzah and a light ṣād, to the two Medinan readers and Ibn ‘Amir. The remaining readers have وَوَصَّى, with a doubled ṣād and no hamzah.',
  );

  const baghawi = ScholarlyReferenceDetail(
    id: 'preview-reference-baghawi-baqarah-132',
    titleAr: 'مَعَالِمُ التَّنْزِيلِ',
    titleEn: 'Ma‘alim al-Tanzil',
    authorAr: 'الْحُسَيْنُ بْنُ مَسْعُودٍ الْبَغَوِيُّ',
    citationDetail: 'تفسير سورة البقرة، الآية ١٣٢',
    sourceLocator:
        'https://quran.ksu.edu.sa/tafseer/baghawy/sura2-aya132.html',
    quotationAr:
        'قرأ أهل المدينة والشام: «وَأَوْصَى» بالألف، وقرأ الباقون: «وَوَصَّى» مشددًا، وهما لغتان مثل «أَنْزَلَ» و«نَزَّلَ».',
    quotationEn:
        'Al-Baghawi records the two forms and describes them as two linguistic forms, like أَنْزَلَ and نَزَّلَ.',
  );

  const awsaClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-132-awsa',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-132-awsa',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'نسب ابن الجزري قراءة «وَأَوْصَى» إلى المدنيين وابن عامر، وذكر الهمزة وتخفيف الصاد.',
    textEn:
        'Ibn al-Jazari attributes وَأَوْصَى to the two Medinan readers and Ibn ‘Amir, describing its hamzah and light ṣād.',
    references: [nashr],
  );

  const wassaaClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-132-wassaa',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-baqarah-132-wassaa',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'ذكر ابن الجزري أن باقي القراء يقرؤون «وَوَصَّى» بتشديد الصاد من غير همزة.',
    textEn:
        'Ibn al-Jazari records the remaining readers with وَوَصَّى, the doubled ṣād form without hamzah.',
    references: [nashr],
  );

  const linguisticClaim = ScholarlyClaimDetail(
    id: 'preview-claim-baqarah-132-linguistic',
    claimType: 'linguistic_analysis',
    subjectId: 'preview-insight-baqarah-132-linguistic',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'وصف البغوي «أَوْصَى» و«وَصَّى» بأنهما لغتان، ومثّل لهما بـ«أَنْزَلَ» و«نَزَّلَ».',
    textEn:
        'Al-Baghawi describes أَوْصَى and وَصَّى as two linguistic forms and compares them with أَنْزَلَ and نَزَّلَ.',
    references: [baghawi],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-baqarah-132-linguistic',
    type: 'linguistic_observation',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'يختلف الفعلان في البناء الصرفي: «أَوْصَى» على وزن أَفْعَلَ، و«وَصَّى» على وزن فَعَّلَ. ونقل البغوي أنهما لغتان في هذا الموضع، ومثّل لذلك بـ«أَنْزَلَ» و«نَزَّلَ». لذلك لا تُنشئ هذه الملاحظة وحدها دعوى بوجود فرق دلالي مستقل بين القراءتين؛ بل تحفظ اختلاف الصيغة مع تفسير البغوي له.',
    explanationEn:
        'The verbs differ morphologically: أَوْصَى is Form IV (أَفْعَلَ), while وَصَّى is Form II (فَعَّلَ). Al-Baghawi describes them here as two linguistic forms and compares them with أَنْزَلَ and نَزَّلَ. This source supports recording the morphological contrast, but not asserting a separate semantic implication between the readings.',
    claims: [linguisticClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'وَوَصَّىٰ بِهَا إِبْرَاهِيمُ بَنِيهِ وَيَعْقُوبُ يَا بَنِيَّ إِنَّ اللَّهَ اصْطَفَىٰ لَكُمُ الدِّينَ فَلَا تَمُوتُنَّ إِلَّا وَأَنْتُمْ مُسْلِمُونَ',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-baqarah-132-awsa',
        textAr: 'وَأَوْصَىٰ',
        description: 'Form IV: hamzah between the two wāws, with a light ṣād.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-baqarah-132-wassaa',
        textAr: 'وَوَصَّىٰ',
        description: 'Form II: doubled ṣād, without the intervening hamzah.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [awsaClaim, wassaaClaim, linguisticClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}



VariantDetail _buildAnNisaFatabayyanuPreview(VariantExplorerItem item) {
  const nashr = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-an-nisa-94',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '٢',
    citationDetail: 'فرش سورة النساء، الآية ٩٤',
    sourceLocator:
        'https://gcp.islamweb.net/ar/library/content/70/233/سورة-النساء',
    quotationAr:
        'قرأ حمزة والكسائي وخلف في الثلاثة «فَتَثَبَّتُوا» من التثبّت، وقرأ الباقون في الثلاثة من التبيّن.',
    quotationEn:
        'Ibn al-Jazari attributes فَتَثَبَّتُوا at all three locations to Hamzah, al-Kisa’i, and Khalaf; the remaining readers have the form from التبيّن.',
  );

  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-an-nisa-94',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    citationDetail: 'تفسير سورة النساء، الآية ٩٤',
    sourceLocator: 'https://quran.ksu.edu.sa/tafseer/tabary/sura4-aya94.html',
    quotationAr:
        'بمعنى التثبّت، الذي هو خلاف العجلة. وقال: «بمعنى واحد، وإن اختلفت بهما الألفاظ».',
    quotationEn:
        'Al-Tabari glosses تثبّت as the opposite of haste, then explicitly states that the two readings convey one meaning despite their different wording.',
  );

  const tabayyunClaim = ScholarlyClaimDetail(
    id: 'preview-claim-an-nisa-94-tabayyanu',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-an-nisa-94-tabayyanu',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ الباقون «فَتَبَيَّنُوا» من التبيّن في المواضع الثلاثة، كما نقل ابن الجزري.',
    textEn:
        'Ibn al-Jazari records the remaining readers with فَتَبَيَّنُوا, from التبيّن, at all three locations.',
    references: [nashr],
  );

  const tathabbutClaim = ScholarlyClaimDetail(
    id: 'preview-claim-an-nisa-94-tathabbutu',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-an-nisa-94-tathabbutu',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ حمزة والكسائي وخلف «فَتَثَبَّتُوا» من التثبّت في المواضع الثلاثة، كما نقل ابن الجزري.',
    textEn:
        'Ibn al-Jazari attributes فَتَثَبَّتُوا, from التثبّت, at all three locations to Hamzah, al-Kisa’i, and Khalaf.',
    references: [nashr],
  );

  const tafsirClaim = ScholarlyClaimDetail(
    id: 'preview-claim-an-nisa-94-tafsir',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-an-nisa-94',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'بيّن الطبري معنى التبيّن بالتأني والنظر والكشف حتى يتضح، ومعنى التثبّت بأنه خلاف العجلة، ثم صرّح بأن القراءتين بمعنى واحد.',
    textEn:
        'Al-Tabari explains التبيّن as deliberation, examination, and uncovering until the matter becomes clear; he explains التثبّت as the opposite of haste, then states that the two readings have one meaning.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-an-nisa-94',
    type: 'linguistic_observation',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'يفسّر الطبري «فَتَبَيَّنُوا» بالتأنّي والنظر والكشف حتى يتضح الأمر، ويفسّر «فَتَثَبَّتُوا» بالتثبّت الذي هو خلاف العجلة. ثم يصرّح بأن القراءتين «بمعنى واحد، وإن اختلفت بهما الألفاظ»، ويعلّل ذلك بأن المتثبّت متبيّن والمتبيّن متثبّت. فهذا مثال على اختلاف اللفظ والتصوير اللغوي مع تقارب المعنى، لا على نتيجتين تفسيريّتين متعارضتين أو معنيين مستقلّين بالضرورة.',
    explanationEn:
        'Al-Tabari explains فَتَبَيَّنُوا through deliberation, examination, and uncovering until the matter is clear. He explains فَتَثَبَّتُوا as exercising restraint rather than haste. He then explicitly says the two readings have “one meaning, though their wording differs”: the person who proceeds carefully is thereby ascertaining, and the one who ascertains is proceeding carefully. This is a documented example of lexical and expressive variation with convergent meaning—not two conflicting tafsir outcomes or necessarily two independent meanings.',
    claims: [tafsirClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'يَا أَيُّهَا الَّذِينَ آمَنُوا إِذَا ضَرَبْتُمْ فِي سَبِيلِ اللَّهِ فَتَبَيَّنُوا وَلَا تَقُولُوا لِمَنْ أَلْقَىٰ إِلَيْكُمُ السَّلَامَ لَسْتَ مُؤْمِنًا تَبْتَغُونَ عَرَضَ الْحَيَاةِ الدُّنْيَا فَعِنْدَ اللَّهِ مَغَانِمُ كَثِيرَةٌ كَذَٰلِكَ كُنْتُمْ مِنْ قَبْلُ فَمَنَّ اللَّهُ عَلَيْكُمْ فَتَبَيَّنُوا إِنَّ اللَّهَ كَانَ بِمَا تَعْمَلُونَ خَبِيرًا',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-an-nisa-94-tabayyanu',
        textAr: 'فَتَبَيَّنُوا',
        description:
            'From التبيّن: to ascertain through deliberation, examination, and clarification.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-an-nisa-94-tathabbutu',
        textAr: 'فَتَثَبَّتُوا',
        description:
            'From التثبّت: to proceed carefully and avoid haste.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [tabayyunClaim, tathabbutClaim, tafsirClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}


VariantDetail _buildAnNisaLamastumPreview(VariantExplorerItem item) {
  const nashr = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-an-nisa-43',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '٢',
    page: '٢٥٠',
    citationDetail: 'اختلاف لامستم في النساء ٤٣ والمائدة ٦',
    sourceLocator: 'https://www.jamharah.net/showthread.php?t=27555',
    quotationAr:
        'وَاخْتَلَفُوا فِي: لَامَسْتُمُ هُنَا وَالْمَائِدَةِ فَقَرَأَ حَمْزَةُ وَالْكِسَائِيُّ وَخَلَفٌ بِغَيْرِ أَلِفٍ فِيهِمَا، وَقَرَأَ الْبَاقُونَ فِيهِمَا بِالْأَلِفِ.',
    quotationEn:
        'In al-Nashr (2/250), Ibn al-Jazari records Hamzah, al-Kisa’i, and Khalaf without the alif at both locations; the remaining readers have the alif.',
  );

  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-an-nisa-43',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    citationDetail: 'تفسير سورة النساء، الآية ٤٣',
    sourceLocator: 'https://quran.ksu.edu.sa/tafseer/tabary/sura4-aya43.html',
    quotationAr:
        'وَهُمَا قِرَاءَتَانِ مُتَقَارِبَتَا الْمَعْنَى، لِأَنَّهُ لَا يَكُونُ الرَّجُلُ لَامِسًا امْرَأَتَهُ إِلَّا وَهِيَ لَامِسَتْهُ، فَاللَّمْسُ فِي ذَلِكَ يَدُلُّ عَلَى مَعْنَى اللِّمَاسِ، وَاللِّمَاسُ عَلَى مَعْنَى اللَّمْسِ مِنْ كُلِّ وَاحِدٍ مِنْهُمَا صَاحِبَهُ، فَبِأَيِّ الْقِرَاءَتَيْنِ قَرَأَ ذَلِكَ الْقَارِئُ فَمُصِيبٌ لِاتِّفَاقِ مَعْنَيَيْهِمَا.',
    quotationEn:
        'Al-Tabari describes the two readings as close in meaning: each spouse is both touching and being touched by the other, so he considers the two expressions concordant in meaning.',
  );

  const longFormClaim = ScholarlyClaimDetail(
    id: 'preview-claim-an-nisa-43-lamastum',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-an-nisa-43-lamastum',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ الباقون «لَامَسْتُمُ» بالألف، كما نقل ابن الجزري.',
    textEn:
        'Ibn al-Jazari records the remaining readers with لَامَسْتُمُ, retaining the alif.',
    references: [nashr],
  );

  const shortFormClaim = ScholarlyClaimDetail(
    id: 'preview-claim-an-nisa-43-lamastum-short',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-an-nisa-43-lamastum-short',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ حمزة والكسائي وخلف «لَمَسْتُمُ» بحذف الألف، كما نص ابن الجزري في النشر.',
    textEn:
        'The short form لَمَسْتُمُ is attributed to Hamzah, al-Kisa’i, and Khalaf in Ibn al-Jazari’s al-Nashr.',
    references: [nashr],
  );

  const tafsirClaim = ScholarlyClaimDetail(
    id: 'preview-claim-an-nisa-43-convergence',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-an-nisa-43',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'صرّح الطبري بأن القراءتين متقاربتا المعنى، ووجّه ذلك بأن كلًّا من الزوجين لامس صاحبه.',
    textEn:
        'Al-Tabari explicitly describes the two readings as close in meaning and explains their convergence through the reciprocal nature of touching between spouses.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-an-nisa-43',
    type: 'linguistic_observation',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'يختلف اللفظان في الصيغة الصرفية: «لَامَسْتُمُ» على صيغة فَاعَلَ، و«لَمَسْتُمُ» على صيغة فَعَلَ. وقد نص الطبري على أن القراءتين متقاربتا المعنى، وعلّل ذلك بأن الرجل لا يكون لامسًا امرأته إلا وهي لامسته. وينبغي فصل هذا التوجيه المتعلق بتقارب القراءتين عن الخلاف التفسيري الأوسع في المراد بالملامسة في الآية؛ فلا تُستنبط من حذف الألف وحده نتيجة فقهية أو حسم لذلك الخلاف.',
    explanationEn:
        'The forms differ morphologically: لَامَسْتُمُ follows Form III (فَاعَلَ), while لَمَسْتُمُ follows Form I (فَعَلَ). Al-Tabari explicitly calls the readings close in meaning, reasoning that a man does not touch his wife without her also touching him. This observation about the convergence of the readings must be kept distinct from the wider tafsir debate over what al-lams refers to in the verse. The presence or absence of the alif alone should not be presented as settling that debate or establishing a legal ruling.',
    claims: [tafsirClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'وَإِنْ كُنْتُمْ مَرْضَىٰ أَوْ عَلَىٰ سَفَرٍ أَوْ جَاءَ أَحَدٌ مِنْكُمْ مِنَ الْغَائِطِ أَوْ لَامَسْتُمُ النِّسَاءَ فَلَمْ تَجِدُوا مَاءً فَتَيَمَّمُوا صَعِيدًا طَيِّبًا',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-an-nisa-43-lamastum',
        textAr: 'أَوْ لَامَسْتُمُ النِّسَاءَ',
        description:
            'Form III (فَاعَلَ): the alif after the lām is present.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-an-nisa-43-lamastum-short',
        textAr: 'أَوْ لَمَسْتُمُ النِّسَاءَ',
        description:
            'Form I (فَعَلَ): the alif after the lām is omitted.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [longFormClaim, shortFormClaim, tafsirClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}

 
VariantDetail _buildAlBaqarahYakhdaunPreview(VariantExplorerItem item) {
  const nashr = ScholarlyReferenceDetail(
    id: 'preview-reference-nashr-al-baqarah-2-9',
    titleAr: 'النَّشْرُ فِي الْقِرَاءَاتِ الْعَشْرِ',
    titleEn: 'Al-Nashr fi al-Qira’at al-‘Ashr',
    authorAr: 'مُحَمَّدُ بْنُ مُحَمَّدِ ابْنُ الْجَزَرِيِّ',
    volume: '٢',
    page: '٢٠٧',
    citationDetail: 'ذكر اختلافهم في سورة البقرة، الآية ٩',
    sourceLocator:
        'https://najafdesertlibrary.com/book/النشر-في-القراءات-العشر/v/2/p/207',
    quotationAr:
        'واختلفوا في (وما يخادعون) فقرأ نافع وابن كثير وأبو عمرو بضم الياء وألف بعد الخاء وكسر الدال. وقرأ الباقون بفتح الياء وسكون الخاء وفتح الدال من غير ألف.',
    quotationEn:
        'Ibn al-Jazari attributes يُخَادِعُونَ (with the alif) to Nafi‘, Ibn Kathir, and Abu ‘Amr; the remaining readers have يَخْدَعُونَ without the alif.',
  );

  const tabari = ScholarlyReferenceDetail(
    id: 'preview-reference-tabari-al-baqarah-2-9',
    titleAr: 'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
    titleEn: 'Jami‘ al-Bayan ‘an Ta’wil Ay al-Qur’an',
    authorAr: 'مُحَمَّدُ بْنُ جَرِيرٍ الطَّبَرِيُّ',
    citationDetail: 'تفسير سورة البقرة، الآية ٩',
    sourceLocator: 'https://quran.ksu.edu.sa/tafseer/tabary/sura2-aya9.html',
    quotationAr:
        'فالواجب إذًا أن يكون الصحيح من القراءة: (وَمَا يَخْدَعُونَ إِلَّا أَنْفُسَهُمْ) دون (وما يخادعون).',
    quotationEn:
        'Al-Tabari explicitly argues that the reading without the alif is preferable, based on his grammatical and contextual analysis.',
  );

  const yakhdaunClaim = ScholarlyClaimDetail(
    id: 'preview-claim-al-baqarah-2-9-yakhdaun',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-al-baqarah-2-9-yakhdaun',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ الباقون «وَمَا يَخْدَعُونَ» بفتح الياء وسكون الخاء وفتح الدال من غير ألف، كما نقل ابن الجزري.',
    textEn:
        'Ibn al-Jazari records the remaining readers with وَمَا يَخْدَعُونَ, without the alif after the khāʾ.',
    references: [nashr],
  );

  const yukhadiunClaim = ScholarlyClaimDetail(
    id: 'preview-claim-al-baqarah-2-9-yukhadiun',
    claimType: 'reading_attribution',
    subjectId: 'preview-reading-al-baqarah-2-9-yukhadiun',
    subjectLabel: 'Reading form',
    verificationStatus: 'unreviewed',
    textAr:
        'قرأ نافع وابن كثير وأبو عمرو «وَمَا يُخَادِعُونَ» بضم الياء وألف بعد الخاء وكسر الدال، كما نقل ابن الجزري.',
    textEn:
        'Ibn al-Jazari attributes وَمَا يُخَادِعُونَ, with the alif, to Nafi‘, Ibn Kathir, and Abu ‘Amr.',
    references: [nashr],
  );

  const tafsirClaim = ScholarlyClaimDetail(
    id: 'preview-claim-al-baqarah-2-9-tabari',
    claimType: 'tafsir_discussion',
    subjectId: 'preview-insight-al-baqarah-2-9',
    subjectLabel: 'Meaning Insight',
    verificationStatus: 'unreviewed',
    textAr:
        'رجّح الطبري قراءة «يَخْدَعُونَ» في تفسيره، واحتجّ لذلك بدلالة صيغة المفاعلة وبسياق الآية، وهذا ترجيح الطبري التفسيري لا حكم على ثبوت القراءة الأخرى.',
    textEn:
        'Al-Tabari prefers يَخْدَعُونَ in his tafsir, arguing from the semantics of the Form III construction and the verse context. This records his exegetical preference, not a judgment that the other canonical reading is inauthentic.',
    references: [tabari],
  );

  const insight = MeaningInsightDetail(
    id: 'preview-insight-al-baqarah-2-9',
    type: 'tafsir_implication',
    interpretationStatus: 'unreviewed',
    explanationAr:
        'يختلف اللفظان صرفيًّا: «يَخْدَعُونَ» من خَدَعَ، و«يُخَادِعُونَ» من خَادَعَ. وقد ناقش الطبري دلالة صيغة المفاعلة، ورجّح قراءة «يَخْدَعُونَ» في هذا الموضع بناءً على تحليله اللغوي والسياقي. وهذا ترجيح تفسيري منسوب إليه، لا إجماع، ولا نفي لقراءة «يُخَادِعُونَ» الثابتة في القراءات العشر. كما أن توجيه صيغة المفاعلة عند أهل اللغة والتفسير ليس محصورًا في تحليل واحد؛ لذلك لا ينبغي تحويل هذا المثال إلى دعوى أن كل صيغة تنتج معنى مستقلًّا متفقًا عليه.',
    explanationEn:
        'The forms differ morphologically: يَخْدَعُونَ is Form I (خَدَعَ), while يُخَادِعُونَ is Form III (خَادَعَ). Al-Tabari discusses the semantic force of the Form III construction and prefers the Form I reading here on grammatical and contextual grounds. This is his attributed exegetical preference, not a consensus and not a denial of the canonical status of يُخَادِعُونَ. Linguists and exegetes have offered more than one analysis of the Form III expression, so the contrast should not be turned into a claim that the readings necessarily produce two agreed, independent meanings.',
    claims: [tafsirClaim],
  );

  return VariantDetail(
    id: item.id,
    variantCode: item.variantCode,
    surahNumber: item.surahNumber,
    ayahNumber: item.ayahNumber,
    ayahTextAr:
        'يُخَادِعُونَ اللَّهَ وَالَّذِينَ آمَنُوا وَمَا يَخْدَعُونَ إِلَّا أَنْفُسَهُمْ وَمَا يَشْعُرُونَ',
    descriptionAr: item.descriptionAr,
    descriptionEn: item.descriptionEn,
    readings: const [
      VariantReadingDetail(
        id: 'preview-reading-al-baqarah-2-9-yakhdaun',
        textAr: 'وَمَا يَخْدَعُونَ إِلَّا أَنْفُسَهُمْ',
        description:
            'Form I (فَعَلَ): from خَدَعَ, without an alif after the khāʾ.',
        transmissions: [],
      ),
      VariantReadingDetail(
        id: 'preview-reading-al-baqarah-2-9-yukhadiun',
        textAr: 'وَمَا يُخَادِعُونَ إِلَّا أَنْفُسَهُمْ',
        description:
            'Form III (فَاعَلَ): from خَادَعَ, with an alif after the khāʾ.',
        transmissions: [],
      ),
    ],
    insights: [insight],
    rules: const [],
    claims: [yakhdaunClaim, yukhadiunClaim, tafsirClaim],
    isDevelopmentPreview: true,
    previewSourceCitation: item.sourceCitation,
    previewSourceUrl: item.sourceUrl,
  );
}
