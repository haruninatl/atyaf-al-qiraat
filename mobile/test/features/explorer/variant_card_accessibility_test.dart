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
      final firstForm = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Reading form 1',
      );
      final secondForm = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Reading form 2',
      );
      expect(firstForm, findsOneWidget);
      expect(secondForm, findsOneWidget);
      expect(tester.widget<Semantics>(firstForm).explicitChildNodes, isTrue);
      expect(tester.widget<Semantics>(secondForm).explicitChildNodes, isTrue);
      final firstFormDirection = find.ancestor(
        of: find.text('مَالِكِ'),
        matching: find.byType(Directionality),
      );
      final secondFormDirection = find.ancestor(
        of: find.text('مَلِكِ'),
        matching: find.byType(Directionality),
      );
      expect(firstFormDirection, findsAtLeastNWidgets(1));
      expect(secondFormDirection, findsAtLeastNWidgets(1));
      expect(
        tester.widget<Directionality>(firstFormDirection.first).textDirection,
        TextDirection.rtl,
      );
      expect(
        tester.widget<Directionality>(secondFormDirection.first).textDirection,
        TextDirection.rtl,
      );
      expect(
        tester.getSemantics(find.text('مَالِكِ')).getSemanticsData().label,
        contains('مَالِكِ'),
      );
      expect(
        tester.getSemantics(find.text('مَلِكِ')).getSemanticsData().label,
        contains('مَلِكِ'),
      );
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
      expect(
        cardSemantics.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );

      final locationGroup = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label ==
                'Qur’anic location: Surah 1, Ayah 4',
      );
      expect(locationGroup, findsOneWidget);
      expect(tester.widget<Semantics>(locationGroup).explicitChildNodes, isTrue);
      expect(
        find.descendant(of: locationGroup, matching: find.text('سورة الفاتحة')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: locationGroup,
          matching: find.text('Surah 1 · Ayah 4'),
        ),
        findsOneWidget,
      );

      final identifierGroup = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Variant identifier: FAT-001',
      );
      expect(identifierGroup, findsOneWidget);
      expect(tester.widget<Semantics>(identifierGroup).explicitChildNodes, isTrue);
      expect(
        find.descendant(of: identifierGroup, matching: find.text('FAT-001')),
        findsOneWidget,
      );
      expect(find.text('Meaning insights'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Meaning insights available',
        ),
        findsOneWidget,
      );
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

      expect(find.text('Development preview'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Development preview. Not part of an approved production dataset.',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label ==
                  'Variant identifier: PREVIEW-001',
        ),
        findsOneWidget,
      );
      expect(find.text('Meaning insights'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label == 'Meaning insights available',
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    } finally {
      semanticsHandle.dispose();
    }
  });
}
