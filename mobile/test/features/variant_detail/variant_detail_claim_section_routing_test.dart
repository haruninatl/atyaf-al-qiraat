import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'routes each scholarly claim to its subject section exactly once',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final item = developmentVariantPreviewItems.firstWhere(
        (candidate) => candidate.id == 'preview-al-fatihah-1-4-malik',
      );
      final detail = buildDevelopmentVariantDetailPreview(item);

      try {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(900, 1000);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              variantDetailProvider(detail.id).overrideWith(
                (ref) async => detail,
              ),
            ],
            child: MaterialApp(
              home: VariantDetailScreen(variantId: detail.id),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final insightClaimIds = detail.insights
            .expand((insight) => insight.claims)
            .map((claim) => claim.id)
            .toSet();
        final generalEvidenceClaimIds = detail.claims
            .where((claim) => claim.subjectLabel != 'Meaning Insight')
            .map((claim) => claim.id)
            .toSet();

        expect(insightClaimIds, isNotEmpty);
        expect(generalEvidenceClaimIds, isNotEmpty);
        expect(
          insightClaimIds.intersection(generalEvidenceClaimIds),
          isEmpty,
          reason: 'Meaning Insight claims belong inside their own insight, not in the general evidence section',
        );
        expect(
          insightClaimIds.union(generalEvidenceClaimIds),
          detail.claims.map((claim) => claim.id).toSet(),
          reason: 'Every claim must be routed to one visible subject section',
        );

        final expectedGroupsByLabel = <String, int>{};
        for (final claim in detail.claims) {
          final label = 'Scholarly claim: ${claim.subjectLabel}, ${claim.claimType}';
          expectedGroupsByLabel.update(
            label,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
        }

        for (final claim in detail.claims) {
          final sectionTitle = claim.subjectLabel == 'Meaning Insight'
              ? 'Meaning Insights'
              : 'References and scholarly evidence';
          await tester.scrollUntilVisible(find.text(sectionTitle).at(0), 500);
          await tester.pumpAndSettle();

          final label = 'Scholarly claim: ${claim.subjectLabel}, ${claim.claimType}';
          final groups = find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.label == label,
          );
          final expectedCount = expectedGroupsByLabel[label]!;
          expect(groups, findsNWidgets(expectedCount), reason: label);
          expect(
            tester.widget<Semantics>(groups.first).explicitChildNodes,
            isTrue,
            reason: 'Claim evidence should remain grouped with its own source material',
          );
        }

        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    },
  );
}
