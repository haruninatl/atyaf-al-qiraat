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

        // ListView scroll positions can be restored between preview records.
        // Bring the first section into the built viewport before asserting it.
        await tester.scrollUntilVisible(
          find.text('Reading forms'),
          -400,
        );
        await tester.pumpAndSettle();
        expect(find.text('Reading forms'), findsOneWidget, reason: item.id);
        for (final reading in detail.readings) {
          expect(
            find.text(reading.textAr),
            findsWidgets,
            reason: '${item.id}: ${reading.textAr}',
          );
        }
        expect(tester.takeException(), isNull, reason: item.id);

        await tester.scrollUntilVisible(
          find.text('References and scholarly evidence'),
          400,
        );
        await tester.pumpAndSettle();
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
