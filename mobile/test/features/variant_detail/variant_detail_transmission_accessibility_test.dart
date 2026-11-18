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

        final displayedText = tester
            .widgetList<Text>(find.byType(Text))
            .map((widget) => widget.data)
            .whereType<String>()
            .toList();
        final firstQari = displayedText.indexOf('Nafi‘');
        final warsh = displayedText.indexOf('Warsh');
        final azraq = displayedText.indexOf('Tariq al-Azraq');
        final secondQari = displayedText.lastIndexOf('Nafi‘');
        final qalun = displayedText.indexOf('Qalun');
        final abuNashit =
            displayedText.indexOf('Tariq Abi Nashit (through Ibn Buwyan)');
        expect(firstQari, greaterThanOrEqualTo(0));
        expect(warsh, greaterThan(firstQari));
        expect(azraq, greaterThan(warsh));
        expect(secondQari, greaterThan(azraq));
        expect(qalun, greaterThan(secondQari));
        expect(abuNashit, greaterThan(qalun));

        const associationLabels = [
          'Transmission association: Nafi‘, Warsh, Tariq al-Azraq',
          'Transmission association: Nafi‘, Qalun, Tariq Abi Nashit (through Ibn Buwyan)',
        ];
        for (var index = 0; index < associationLabels.length; index++) {
          final label = associationLabels[index];
          final group = find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.label == label,
          );
          expect(group, findsOneWidget, reason: label);
          expect(
            tester.widget<Semantics>(group).explicitChildNodes,
            isTrue,
            reason: '$label must preserve its hierarchy as child semantics',
          );
          expect(
            find.descendant(
              of: group,
              matching: find.text(
                index == 0 ? 'Nafi‘' : 'Qalun',
              ),
            ),
            findsOneWidget,
            reason: 'The Qāriʾ must remain inside its recorded association',
          );
          expect(
            find.descendant(
              of: group,
              matching: find.text(
                index == 0
                    ? 'Tariq al-Azraq'
                    : 'Tariq Abi Nashit (through Ibn Buwyan)',
              ),
            ),
            findsOneWidget,
            reason: 'The Ṭarīq must remain inside its recorded association',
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
