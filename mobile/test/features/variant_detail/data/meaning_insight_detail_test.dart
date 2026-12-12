import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/features/variant_detail/data/variant_detail_repository.dart';

MeaningInsightDetail _insight({
  String type = 'tafsir_discussion',
  String status = 'unreviewed',
}) =>
    MeaningInsightDetail(
      id: 'insight-test',
      type: type,
      interpretationStatus: status,
      claims: const [],
    );

void main() {
  group('MeaningInsightDetail.isAiGenerated', () {
    test('recognizes an explicit AI-generated type marker', () {
      expect(_insight(type: 'ai_generated').isAiGenerated, isTrue);
    });

    test('recognizes an explicit AI-generated status marker', () {
      expect(_insight(status: 'ai-generated').isAiGenerated, isTrue);
    });

    test('does not infer AI authorship from ordinary scholarly classifications', () {
      expect(
        _insight(type: 'tafsir_discussion', status: 'unreviewed').isAiGenerated,
        isFalse,
      );
      expect(
        _insight(type: 'linguistic_observation', status: 'provisional')
            .isAiGenerated,
        isFalse,
      );
      expect(
        _insight(type: 'semantic_implication', status: 'verified')
            .isAiGenerated,
        isFalse,
      );
    });

    test('does not infer AI authorship from negated or descriptive text', () {
      expect(_insight(type: 'not_ai_generated').isAiGenerated, isFalse);
      expect(_insight(status: 'non-ai-generated').isAiGenerated, isFalse);
      expect(_insight(type: ' AI_GENERATED ').isAiGenerated, isTrue);
    });

    test('matches explicit markers without case sensitivity', () {
      expect(_insight(type: 'AI_GENERATED').isAiGenerated, isTrue);
      expect(_insight(status: 'AI-GENERATED').isAiGenerated, isTrue);
    });
  });
}
