import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'announces the absence of verified locus-level transmission associations',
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
        await tester.scrollUntilVisible(
          find.text('Transmission context'),
          500,
        );
        await tester.pumpAndSettle();

        const emptyMessage =
            'No transmission associations are recorded for this Variant in the current dataset. No attribution is inferred from the reading forms.';
        final message = find.text(emptyMessage);
        expect(message, findsOneWidget);
        expect(tester.getSemantics(message).label, contains(emptyMessage));

        for (final unsupportedName in [
          'نَافِعٌ',
          'Nafi‘',
          'وَرْشٌ',
          'Warsh',
          'طَرِيقُ الْأَزْرَقِ',
          'Tariq al-Azraq',
          'قَالُونٌ',
          'Qalun',
          'طَرِيقُ أَبِي نَشِيطٍ',
          'Tariq Abi Nashit (through Ibn Buwyan)',
        ]) {
          expect(find.text(unsupportedName), findsNothing);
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
