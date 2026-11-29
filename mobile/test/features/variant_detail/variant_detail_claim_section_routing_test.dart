import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

String _claimSemanticsLabel(ScholarlyClaimDetail claim) {
  final claimText = claim.textAr?.trim().isNotEmpty == true
      ? claim.textAr!.trim()
      : claim.textEn?.trim().isNotEmpty == true
          ? claim.textEn!.trim()
          : claim.id;
  final accessibleClaimText = claimText.length > 120
      ? '${claimText.substring(0, 120)}…'
      : claimText;
  return 'Scholarly claim: ${claim.subjectLabel}, ${claim.claimType}, $accessibleClaimText';
}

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
        final accessibleClaimLabels =
            detail.claims.map(_claimSemanticsLabel).toList();
        expect(
          accessibleClaimLabels.toSet(),
          hasLength(accessibleClaimLabels.length),
          reason: 'Distinct scholarly claims must not collapse into identical screen-reader group labels',
        );

        for (final claim in detail.claims) {
          final label = _claimSemanticsLabel(claim);
          expectedGroupsByLabel.update(
            label,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
        }

        for (final claim in detail.claims) {
          final label = 'Scholarly claim: ${claim.subjectLabel}, ${claim.claimType}';
          final groups = find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.label == label,
          );
          for (var attempt = 0; attempt < 10 && groups.evaluate().isEmpty; attempt++) {
            await tester.drag(find.byType(ListView), const Offset(0, -500));
            await tester.pumpAndSettle();
          }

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
