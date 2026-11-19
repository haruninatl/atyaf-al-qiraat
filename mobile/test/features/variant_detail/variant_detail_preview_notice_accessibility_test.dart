import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'announces that development preview content is not production-approved',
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

        const notice =
            'Development preview — this example is source-traceable but is not part of an approved production dataset.';
        final noticeFinder = find.text(notice);
        expect(noticeFinder, findsOneWidget);
        expect(
          find.bySemanticsLabel(
            'Development preview. This example is source-traceable but is not part of an approved production dataset.',
          ),
          findsOneWidget,
        );

        final semantics = tester.getSemantics(noticeFinder).getSemanticsData();
        expect(semantics.label, contains('Development preview'));
        expect(semantics.label, contains('not part of an approved production dataset'));

        final sourceGroup = find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Development example source citation',
        );
        await tester.scrollUntilVisible(sourceGroup, 400);
        await tester.pumpAndSettle();
        expect(sourceGroup, findsOneWidget);
        expect(tester.widget<Semantics>(sourceGroup).explicitChildNodes, isTrue);
        expect(
          find.descendant(
            of: sourceGroup,
            matching: find.text('Source for this development example'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: sourceGroup,
            matching: find.text(detail.previewSourceCitation!),
          ),
          findsOneWidget,
          reason: 'The original Arabic source citation must remain within its accessible group',
        );
        if (detail.previewSourceUrl?.trim().isNotEmpty == true) {
          expect(
            find.descendant(
              of: sourceGroup,
              matching: find.text(detail.previewSourceUrl!),
            ),
            findsOneWidget,
          );
        }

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
