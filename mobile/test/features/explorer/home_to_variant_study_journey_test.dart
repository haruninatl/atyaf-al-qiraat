import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/app.dart';
import 'package:atyafalqiraat/data/database/app_database.dart';
import 'package:atyafalqiraat/features/explorer/data/development_variant_preview.dart';
import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';

void main() {
  testWidgets(
    'student can search for a transmission name and follow it to its Variant study',
    (tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            variantExplorerItemsProvider.overrideWith(
              (ref) async => developmentVariantPreviewItems,
            ),
          ],
          child: const AtyafApp(),
        ),
      );

      await tester.tap(
        find.text('Search locations, reading forms, and sources'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Search'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'نافع');
      await tester.pumpAndSettle();

      expect(find.text('PREVIEW-001'), findsOneWidget);
      expect(find.text('PREVIEW-002'), findsNothing);

      await tester.ensureVisible(find.text('PREVIEW-001'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('PREVIEW-001'));
      await tester.pumpAndSettle();

      expect(find.text('Variant and Qur’anic context'), findsOneWidget);
      expect(find.text('مَلِكِ يَوْمِ الدِّينِ'), findsOneWidget);
      expect(
        find.textContaining('Development preview — this example is source-traceable'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Transmission context'),
        400,
      );
      await tester.pumpAndSettle();

      expect(find.text('Nafi‘'), findsWidgets);
      expect(find.text('Warsh'), findsOneWidget);
      expect(find.text('Tariq al-Azraq'), findsOneWidget);
      expect(find.text('Qalun'), findsOneWidget);
      expect(
        find.text('Tariq Abi Nashit (through Ibn Buwyan)'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
