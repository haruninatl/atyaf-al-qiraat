import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  group('Variant Detail loading and error accessibility', () {
    testWidgets('announces the loading state to screen readers',
        (tester) async {
      final semanticsHandle = tester.ensureSemantics();
      final completer = Completer<VariantDetail>();

      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              variantDetailProvider('pending-variant')
                  .overrideWith((ref) => completer.future),
            ],
            child: const MaterialApp(
              home: VariantDetailScreen(variantId: 'pending-variant'),
            ),
          ),
        );
        await tester.pump();

        expect(
          find.bySemanticsLabel('Loading Variant detail'),
          findsOneWidget,
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semanticsHandle.dispose();
      }
    });

    testWidgets('announces a recoverable detail error to screen readers',
        (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              variantDetailProvider('missing-variant').overrideWith(
                (ref) async => throw StateError('variant unavailable'),
              ),
            ],
            child: const MaterialApp(
              home: VariantDetailScreen(variantId: 'missing-variant'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsLabel(
            'This Variant could not be loaded from the current dataset.',
          ),
          findsOneWidget,
        );
        expect(find.text('Retry'), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semanticsHandle.dispose();
      }
    });
  });
}
