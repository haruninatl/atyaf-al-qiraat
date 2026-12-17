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

  testWidgets('Home search opens the dedicated Search screen', (tester) async {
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

    expect(find.text('Search'), findsOneWidget);
    expect(find.text('No study dataset is available yet.'), findsOneWidget);
    expect(
      find.text(
        'The application is ready, but no approved Variant dataset has been installed on this device.',
      ),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Explore Variants'), findsOneWidget);
  });

  testWidgets('Explore Variants continues to open the Variant Explorer', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          variantExplorerItemsProvider.overrideWith((ref) async => const []),
        ],
        child: const AtyafApp(),
      ),
    );

    await tester.tap(find.text('Explore Variants'));
    await tester.pumpAndSettle();

    expect(find.text('Variants'), findsOneWidget);
    expect(find.text('No Variants are available to explore yet.'), findsOneWidget);
  });

  testWidgets('Home does not invent scholarly examples or verification', (tester) async {
    await tester.pumpWidget(const AtyafApp());
    expect(find.textContaining('مَٰلِكِ'), findsNothing);
    expect(find.textContaining('Verified'), findsNothing);
    expect(find.textContaining('Meaning Insight Available'), findsNothing);
  });
}
