import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/development_variant_detail_preview.dart';
import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets(
    'renders every development Variant Detail through its scholarly evidence section',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final item in developmentVariantPreviewItems) {
        final detail = buildDevelopmentVariantDetailPreview(item);

        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(item.id),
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

        await _dragListUntilBuilt(
          tester,
          find.text('Reading forms'),
        );
        expect(find.text('Reading forms'), findsOneWidget, reason: item.id);
        for (final reading in detail.readings) {
          expect(
            find.text(reading.textAr),
            findsWidgets,
            reason: '${item.id}: ${reading.textAr}',
          );
        }
        expect(tester.takeException(), isNull, reason: item.id);

        await _dragListUntilBuilt(
          tester,
          find.text('References and scholarly evidence'),
        );
        expect(
          find.text('References and scholarly evidence'),
          findsOneWidget,
          reason: item.id,
        );
        expect(tester.takeException(), isNull, reason: item.id);
      }
    },
  );
}

Future<void> _dragListUntilBuilt(
  WidgetTester tester,
  Finder target,
) async {
  final list = find.byType(ListView);
  for (var attempt = 0; attempt < 30; attempt++) {
    if (target.evaluate().isNotEmpty) return;

    // Drag the concrete ListView rather than relying on the test binding's
    // implicit Scrollable finder, which can be absent during widget rebuilds.
    await tester.drag(list, const Offset(0, -400));
    await tester.pumpAndSettle();
  }

  expect(target, findsOneWidget);
}
