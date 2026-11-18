import 'dart:ui' show SemanticsAction;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/explorer/data/variant_explorer_repository.dart';
import 'package:atyafalqiraat/features/explorer/presentation/variant_card.dart';

void main() {
  testWidgets('exposes reading forms and a tappable Variant card to assistive technology',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    var tapped = false;

    try {
      const item = VariantExplorerItem(
        id: 'variant-card-accessibility',
        variantCode: 'FAT-001',
        surahNumber: 1,
        ayahNumber: 4,
        readingForms: ['مَالِكِ', 'مَلِكِ'],
        hasMeaningInsights: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VariantCard(
              item: item,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      final cardSemantics = tester.getSemantics(find.byType(InkWell));
      final accessibleLabel = cardSemantics.getSemanticsData().label;
      expect(accessibleLabel, contains('مَالِكِ'));
      expect(accessibleLabel, contains('مَلِكِ'));
      expect(
        cardSemantics.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: 'A Variant card should be announced as an actionable item',
      );

      await tester.tap(find.byType(InkWell));
      await tester.pump();
      expect(tapped, isTrue);
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('announces the unavailable reading-form state without inventing a form',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();

    try {
      const item = VariantExplorerItem(
        id: 'variant-card-empty-readings',
        variantCode: 'EMPTY-001',
        surahNumber: 1,
        ayahNumber: 1,
        readingForms: [],
        hasMeaningInsights: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VariantCard(
              item: item,
              onTap: () {},
            ),
          ),
        ),
      );

      final cardSemantics = tester.getSemantics(find.byType(InkWell));
      final accessibleLabel = cardSemantics.getSemanticsData().label;
      expect(
        accessibleLabel,
        contains('Reading forms are not available in this dataset.'),
      );
      expect(accessibleLabel, isNot(contains('مَالِكِ')));
      expect(accessibleLabel, isNot(contains('مَلِكِ')));
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('announces Qur’anic location, Variant code, and only documented insight availability',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();

    try {
      const item = VariantExplorerItem(
        id: 'variant-card-context-accessibility',
        variantCode: 'FAT-001',
        surahNumber: 1,
        ayahNumber: 4,
        readingForms: ['مَالِكِ', 'مَلِكِ'],
        hasMeaningInsights: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VariantCard(
              item: item,
              onTap: () {},
            ),
          ),
        ),
      );

      final cardSemantics = tester.getSemantics(find.byType(InkWell));
      final accessibleLabel = cardSemantics.getSemanticsData().label;
      expect(accessibleLabel, contains('سورة الفاتحة'));
      expect(accessibleLabel, contains('Surah 1 · Ayah 4'));
      expect(accessibleLabel, contains('FAT-001'));
      expect(accessibleLabel, contains('Meaning insights'));
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });

  testWidgets('announces preview status without implying undocumented meaning insights',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();

    try {
      const item = VariantExplorerItem(
        id: 'variant-card-preview-status-accessibility',
        variantCode: 'PREVIEW-001',
        surahNumber: 1,
        ayahNumber: 4,
        readingForms: ['مَالِكِ', 'مَلِكِ'],
        hasMeaningInsights: false,
        isDevelopmentPreview: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VariantCard(
              item: item,
              onTap: () {},
            ),
          ),
        ),
      );

      final accessibleLabel =
          tester.getSemantics(find.byType(InkWell)).getSemanticsData().label;
      expect(accessibleLabel, contains('Development preview'));
      expect(accessibleLabel, contains('PREVIEW-001'));
      expect(accessibleLabel, isNot(contains('Meaning insights')));
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });

}


  testWidgets('announces preview status without implying undocumented meaning insights',
      (tester) async {
    final semanticsHandle = tester.ensureSemantics();

    try {
      const item = VariantExplorerItem(
        id: 'variant-card-preview-status-accessibility',
        variantCode: 'PREVIEW-001',
        surahNumber: 1,
        ayahNumber: 4,
        readingForms: ['مَالِكِ', 'مَلِكِ'],
        hasMeaningInsights: false,
        isDevelopmentPreview: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VariantCard(
              item: item,
              onTap: () {},
            ),
          ),
        ),
      );

      final accessibleLabel =
          tester.getSemantics(find.byType(InkWell)).getSemanticsData().label;
      expect(accessibleLabel, contains('Development preview'));
      expect(accessibleLabel, contains('PREVIEW-001'));
      expect(accessibleLabel, isNot(contains('Meaning insights')));
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
