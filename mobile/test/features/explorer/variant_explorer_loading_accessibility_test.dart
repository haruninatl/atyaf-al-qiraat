import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_explorer_screen.dart';

void main() {
  testWidgets('announces the Explorer loading state to screen readers',
      (tester) async {
    final pendingItems = Completer<List<VariantExplorerItem>>();
    final semanticsHandle = tester.ensureSemantics();

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            variantExplorerItemsProvider.overrideWith(
              (ref) => pendingItems.future,
            ),
          ],
          child: const MaterialApp(
            home: VariantExplorerScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.bySemanticsLabel('Loading Variants'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
