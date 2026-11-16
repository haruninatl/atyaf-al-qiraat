import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/core/theme/app_colors.dart';

void main() {
  group('AtyafColors text contrast', () {
    test('body and supporting text meet WCAG AA on primary surfaces', () {
      _expectTextContrast(
        AtyafColors.textPrimary,
        AtyafColors.backgroundPrimary,
        'primary text on the app background',
      );
      _expectTextContrast(
        AtyafColors.textPrimary,
        AtyafColors.backgroundElevated,
        'primary text on elevated surfaces',
      );
      _expectTextContrast(
        AtyafColors.textSecondary,
        AtyafColors.backgroundPrimary,
        'secondary text on the app background',
      );
      _expectTextContrast(
        AtyafColors.textSecondary,
        AtyafColors.backgroundSecondary,
        'secondary text on reading-form and transmission panels',
      );
      _expectTextContrast(
        AtyafColors.textSecondary,
        AtyafColors.backgroundElevated,
        'secondary text on Variant cards and detail sections',
      );
      _expectTextContrast(
        AtyafColors.textMuted,
        AtyafColors.backgroundPrimary,
        'muted text on the app background',
      );
      _expectTextContrast(
        AtyafColors.textMuted,
        AtyafColors.backgroundElevated,
        'muted text on elevated surfaces',
      );
      _expectTextContrast(
        AtyafColors.textMuted,
        AtyafColors.backgroundSecondary,
        'muted labels on reading-form and transmission panels',
      );
    });

    test('semantic labels meet WCAG AA on their designated surfaces', () {
      _expectTextContrast(
        AtyafColors.accentPrimary,
        AtyafColors.accentSoft,
        'accent text on the accent surface',
      );
      _expectTextContrast(
        AtyafColors.accentPrimary,
        AtyafColors.backgroundElevated,
        'reference links on elevated surfaces',
      );
      _expectTextContrast(
        AtyafColors.meaningPrimary,
        AtyafColors.backgroundElevated,
        'Meaning Insight labels on Variant cards',
      );
      _expectTextContrast(
        AtyafColors.meaningPrimary,
        AtyafColors.meaningSurface,
        'Meaning Insight labels',
      );
      _expectTextContrast(
        AtyafColors.transmissionPrimary,
        AtyafColors.transmissionSurface,
        'transmission labels',
      );
      _expectTextContrast(
        AtyafColors.referencePrimary,
        AtyafColors.referenceSurface,
        'reference labels',
      );
      _expectTextContrast(
        AtyafColors.verified,
        AtyafColors.verifiedSurface,
        'verified status labels',
      );
      _expectTextContrast(
        AtyafColors.provisional,
        AtyafColors.provisionalSurface,
        'provisional status labels',
      );
      _expectTextContrast(
        AtyafColors.aiGenerated,
        AtyafColors.aiGeneratedSurface,
        'AI-generated status labels',
      );
      _expectTextContrast(
        AtyafColors.warning,
        AtyafColors.warningSurface,
        'warning labels',
      );
      _expectTextContrast(
        AtyafColors.error,
        AtyafColors.errorSurface,
        'error labels',
      );
    });

    test('primary button text and keyboard focus indicator are distinguishable', () {
      _expectTextContrast(
        Colors.white,
        AtyafColors.accentPrimary,
        'white text on primary buttons',
      );
      expect(
        _contrastRatio(
          AtyafColors.focusRing,
          AtyafColors.backgroundPrimary,
        ),
        greaterThanOrEqualTo(3.0),
        reason: 'The focus indicator should have at least 3:1 contrast.',
      );
    });
  });
}

void _expectTextContrast(Color foreground, Color background, String label) {
  expect(
    _contrastRatio(foreground, background),
    greaterThanOrEqualTo(4.5),
    reason: '$label should meet the 4.5:1 WCAG AA text contrast threshold.',
  );
}

double _contrastRatio(Color first, Color second) {
  final firstLuminance = first.computeLuminance();
  final secondLuminance = second.computeLuminance();
  final lighter = firstLuminance > secondLuminance
      ? firstLuminance
      : secondLuminance;
  final darker = firstLuminance > secondLuminance
      ? secondLuminance
      : firstLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}
