import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'exposes each attested Arabic reading form separately in RTL semantics',
    (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      try {
        final item = developmentVariantPreviewItems.firstWhere(
          (candidate) => candidate.id == 'preview-al-fatihah-1-4-malik',
        );
        final detail = buildDevelopmentVariantDetailPreview(item);
        final readingForms =
            detail.readings.map((reading) => reading.textAr).toList();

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

        expect(
          readingForms,
          containsAll(['مَلِكِ يَوْمِ الدِّينِ', 'مَالِكِ يَوْمِ الدِّينِ']),
        );

        for (final form in readingForms) {
          final textFinder = find.text(form).last;
          expect(
            textFinder,
            findsOneWidget,
            reason: 'Each reading form must remain distinct',
          );

          final directionalityFinder = find.ancestor(
            of: textFinder,
            matching: find.byType(Directionality),
          );
          final directionality = tester.widget<Directionality>(
            directionalityFinder.first,
          );
          expect(directionality.textDirection, TextDirection.rtl, reason: form);

          final semantics = tester.getSemantics(textFinder).getSemanticsData();
          expect(
            semantics.label,
            contains(form),
            reason: 'Assistive technology should receive the original Arabic form',
          );
        }

        expect(tester.takeException(), isNull);
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets(
    'announces each reading form as a separately labelled semantic group',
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
            child: const MaterialApp(home: _DetailHost()),
          ),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text('Reading forms'), 500);
        await tester.pumpAndSettle();

        for (var index = 0; index < detail.readings.length; index++) {
          final label = 'Reading form ${index + 1}';
          final group = find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.label == label,
          );
          expect(group, findsOneWidget, reason: label);
          expect(
            tester.widget<Semantics>(group).explicitChildNodes,
            isTrue,
            reason: '$label must expose its child reading text',
          );
          expect(
            tester.getSemantics(group).getSemanticsData().label,
            label,
          );
          expect(
            find.descendant(
              of: group,
              matching: find.text(detail.readings[index].textAr),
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
