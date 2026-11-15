import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';

import 'package:atyafalqiraat/app.dart';

void main() {
  testWidgets('Home presents the approved learning hierarchy', (tester) async {
    await tester.pumpWidget(const AtyafApp());
    expect(find.text('Explore Variants'), findsOneWidget);
    expect(find.text('Variant'), findsOneWidget);
    expect(find.text('Meaning'), findsOneWidget);
    expect(find.text('Understanding'), findsOneWidget);
  });

  testWidgets('Home search opens the searchable Variant Explorer', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantExplorerItemsProvider.overrideWith((ref) async => const []),
        ],
        child: const AtyafApp(),
      ),
    );

    await tester.tap(find.text('Search locations, reading forms, and sources'));
    await tester.pumpAndSettle();

    expect(find.text('Variants'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('No Variants are available to explore yet.'), findsOneWidget);
  });

  testWidgets('Home does not invent scholarly examples or verification', (tester) async {
    await tester.pumpWidget(const AtyafApp());
    expect(find.textContaining('مَٰلِكِ'), findsNothing);
    expect(find.textContaining('Verified'), findsNothing);
    expect(find.textContaining('Meaning Insight Available'), findsNothing);
  });
}
