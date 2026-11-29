import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'exposes Meaning Insight classification and review status without implying AI authorship',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      try {
        final item = developmentVariantPreviewItems.firstWhere(
          (candidate) => candidate.id == 'preview-al-fatihah-1-4-malik',
        );
        final detail = buildDevelopmentVariantDetailPreview(item);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              variantDetailProvider(detail.id).overrideWith(
                (ref) async => detail,
              ),
            ],
            child: const MaterialApp(
              home: _DetailHost(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Meaning Insights'),
          500,
        );
        await tester.pumpAndSettle();

        for (final label in ['tafsir_implication', 'unreviewed']) {
          final semanticsFinder = find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.label == label,
          );
          expect(semanticsFinder, findsOneWidget, reason: label);
          expect(
            tester.getSemantics(semanticsFinder).getSemanticsData().label,
            label,
          );
        }

        expect(find.text('AI-generated explanation'), findsNothing);

        final claimGroup = find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label ==
                  'Scholarly claim: Meaning Insight, tafsir_discussion, يُفَرِّقُ الطَّبَرِيُّ بَيْنَ الْمُلْكِ وَالْمِلْكِ، وَيَذْكُرُ أَنَّ الْمُلْكَ يَتَضَمَّنُ الْمِلْكَ، وَلَيْسَ كُلُّ مَالِكٍ مَلِكًا.',
        );
        expect(claimGroup, findsOneWidget);
        expect(
          tester.widget<Semantics>(claimGroup).explicitChildNodes,
          isTrue,
        );
        expect(
          find.descendant(
            of: claimGroup,
            matching: find.textContaining('يُفَرِّقُ الطَّبَرِيُّ'),
          ),
          findsOneWidget,
        );

        expect(
          find.descendant(
            of: claimGroup,
            matching: find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'),
          ),
          findsOneWidget,
          reason: 'The claim must retain its directly linked scholarly reference',
        );

        const englishClaim =
            'Al-Tabari distinguishes sovereignty (al-mulk) from ownership (al-milk): kingship entails ownership, but ownership does not necessarily entail kingship.';
        final englishClaimFinder = find.text(englishClaim);
        expect(
          find.descendant(of: claimGroup, matching: englishClaimFinder),
          findsOneWidget,
        );
        expect(
          tester.widgetList<Directionality>(
            find.ancestor(
              of: englishClaimFinder,
              matching: find.byType(Directionality),
            ),
          ).any((widget) => widget.textDirection == TextDirection.ltr),
          isTrue,
          reason: 'English claim text must retain left-to-right direction',
        );

        final referenceTitle = find.descendant(
          of: claimGroup,
          matching: find.text('جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ'),
        );
        final referenceGroup = find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label ==
                  'جَامِعُ الْبَيَانِ عَنْ تَأْوِيلِ آيِ الْقُرْآنِ',
        );
        expect(referenceGroup, findsOneWidget);
        expect(
          tester.widget<Semantics>(referenceGroup).explicitChildNodes,
          isTrue,
          reason: 'A reference should expose its title and expanded evidence as separate accessible descendants',
        );
        expect(
          find.descendant(of: referenceGroup, matching: referenceTitle),
          findsOneWidget,
        );
        await tester.scrollUntilVisible(referenceTitle, 400);
        await tester.pumpAndSettle();
        await tester.tap(referenceTitle);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: claimGroup,
            matching: find.text('لا مَلِكَ إلا وهو مالك، وقد يكون المالكُ لا مَلِكًا.'),
          ),
          findsOneWidget,
          reason: 'Expanding the source must expose its Arabic quotation within the claim group',
        );

        final insightGroup = find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Meaning Insight 1',
        );
        expect(insightGroup, findsOneWidget);
        expect(
          tester.widget<Semantics>(insightGroup).explicitChildNodes,
          isTrue,
        );
        expect(
          find.descendant(
            of: insightGroup,
            matching: find.textContaining('الطبري'),
          ),
          findsOneWidget,
        );

        const arabicExplanation =
            'في تفسير هذه الآية، يشرح الطبري الفرق بين الْمُلْكِ والْمِلْكِ: فقراءةُ مَلِكِ تُبرز معنى السلطان والتدبير، وقراءةُ مَالِكِ تُبرز معنى الاختصاص والملكية. وهذا عرضٌ لبحث الطبري التفسيري، لا دعوى بأن كل اختلاف قرائي يلزم أن ينتج معنى مستقلًّا.';
        const englishExplanation =
            'In his discussion of this verse, al-Tabari distinguishes sovereignty and dominion (al-mulk) from possession and ownership (al-milk). The two forms therefore carry related but distinguishable lexical emphases in his explanation. This is an attributed tafsir discussion, not a claim that every qira’ah difference necessarily produces a separate meaning. Al-Tabari’s stated preference for مَلِكِ is his exegetical judgment; it does not negate the canonical status of the other reading.';

        final arabicFinder = find.text(arabicExplanation);
        final englishFinder = find.text(englishExplanation);
        expect(arabicFinder, findsOneWidget);
        expect(englishFinder, findsOneWidget);
        expect(
          tester.widgetList<Directionality>(
              find.ancestor(
                of: arabicFinder,
                matching: find.byType(Directionality),
              ),
            ).any((widget) => widget.textDirection == TextDirection.rtl),
          isTrue,
        );
        expect(
          tester.widgetList<Directionality>(
              find.ancestor(
                of: englishFinder,
                matching: find.byType(Directionality),
              ),
            ).any((widget) => widget.textDirection == TextDirection.ltr),
          isTrue,
        );

        expect(tester.takeException(), isNull);
      } finally {
        semanticsHandle.dispose();
      }
    },
  );
}

class _DetailHost extends StatelessWidget {
  const _DetailHost();

  @override
  Widget build(BuildContext context) => const VariantDetailScreen(
        variantId: 'preview-al-fatihah-1-4-malik',
      );
}
