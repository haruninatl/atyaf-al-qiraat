import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'exposes recorded transmission names with their Arabic and English text directions',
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
          find.text('Transmission context'),
          500,
        );
        await tester.pumpAndSettle();

        const transmissionNames = <(String, TextDirection)>[
          ('نَافِعٌ', TextDirection.rtl),
          ('Nafi‘', TextDirection.ltr),
          ('وَرْشٌ', TextDirection.rtl),
          ('Warsh', TextDirection.ltr),
          ('طَرِيقُ الْأَزْرَقِ', TextDirection.rtl),
          ('Tariq al-Azraq', TextDirection.ltr),
          ('قَالُونٌ', TextDirection.rtl),
          ('Qalun', TextDirection.ltr),
          ('طَرِيقُ أَبِي نَشِيطٍ', TextDirection.rtl),
          ('Tariq Abi Nashit (through Ibn Buwyan)', TextDirection.ltr),
        ];

        for (final (name, direction) in transmissionNames) {
          final finder = find.text(name);
          expect(finder, findsWidgets, reason: '$name should be displayed');

          final text = tester.widget<Text>(finder.first);
          expect(text.textDirection, direction, reason: name);

          final semantics = tester.getSemantics(finder.first).getSemanticsData();
          expect(semantics.label, contains(name), reason: name);
        }

        for (final label in ['Qāriʾ', 'Riwayah', 'Tariq']) {
          expect(find.text(label), findsWidgets);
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
