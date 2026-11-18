import 'dart:ui' show SemanticsAction;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';
import 'package:atyafalqiraat/features/variant_detail/presentation/variant_detail_screen.dart';

void main() {
  testWidgets('exposes Retry as an accessible action and reloads the Variant',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    var attempts = 0;

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantDetailProvider('retry-variant').overrideWith((ref) async {
              attempts++;
              throw StateError('temporary dataset read failure');
            }),
          ],
          child: const MaterialApp(
            home: VariantDetailScreen(variantId: 'retry-variant'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(attempts, 1);
      expect(
        tester
            .getSemantics(find.byType(FilledButton))
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
        reason: 'Retry must be exposed as an actionable control',
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.liveRegion == true,
        ),
        findsOneWidget,
        reason: 'The load failure must be announced as a live update',
      );

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(
        find.bySemanticsLabel(
          'This Variant could not be loaded from the current dataset.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
