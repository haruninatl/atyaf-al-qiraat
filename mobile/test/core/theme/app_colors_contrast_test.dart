import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:atyafalqiraat/core/theme/app_colors.dart';

double contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('semantic color contrast', () {
    test('muted text meets WCAG AA on every application surface', () {
      const surfaces = <String, Color>{
        'primary background': AtyafColors.backgroundPrimary,
        'secondary background': AtyafColors.backgroundSecondary,
        'elevated background': AtyafColors.backgroundElevated,
        'meaning surface': AtyafColors.meaningSurface,
        'transmission surface': AtyafColors.transmissionSurface,
        'reference surface': AtyafColors.referenceSurface,
        'verified surface': AtyafColors.verifiedSurface,
        'provisional surface': AtyafColors.provisionalSurface,
        'AI-generated surface': AtyafColors.aiGeneratedSurface,
        'warning surface': AtyafColors.warningSurface,
        'error surface': AtyafColors.errorSurface,
      };

      for (final entry in surfaces.entries) {
        expect(
          contrastRatio(AtyafColors.textMuted, entry.value),
          greaterThanOrEqualTo(4.5),
          reason: 'Muted text must remain readable on ${entry.key}.',
        );
      }
    });

    test('semantic foreground colors meet WCAG AA on their surfaces', () {
      const pairs = <String, (Color, Color)>{
        'primary text': (AtyafColors.textPrimary, AtyafColors.backgroundPrimary),
        'secondary text': (AtyafColors.textSecondary, AtyafColors.backgroundPrimary),
        'accent': (AtyafColors.accentPrimary, AtyafColors.backgroundPrimary),
        'meaning': (AtyafColors.meaningPrimary, AtyafColors.meaningSurface),
        'transmission': (AtyafColors.transmissionPrimary, AtyafColors.transmissionSurface),
        'reference': (AtyafColors.referencePrimary, AtyafColors.referenceSurface),
        'verified': (AtyafColors.verified, AtyafColors.verifiedSurface),
        'provisional': (AtyafColors.provisional, AtyafColors.provisionalSurface),
        'AI-generated': (AtyafColors.aiGenerated, AtyafColors.aiGeneratedSurface),
        'warning': (AtyafColors.warning, AtyafColors.warningSurface),
        'error': (AtyafColors.error, AtyafColors.errorSurface),
      };

      for (final entry in pairs.entries) {
        expect(
          contrastRatio(entry.value.$1, entry.value.$2),
          greaterThanOrEqualTo(4.5),
          reason: '${entry.key} foreground must meet WCAG AA contrast.',
        );
      }
    });

    test('text colors meet WCAG AA in actual Explorer and Detail combinations', () {
      const pairs = <String, (Color, Color)>{
        'Explorer description on elevated card':
            (AtyafColors.textSecondary, AtyafColors.backgroundElevated),
        'Explorer location label on elevated card':
            (AtyafColors.textSecondary, AtyafColors.backgroundElevated),
        'Explorer count on primary background':
            (AtyafColors.textMuted, AtyafColors.backgroundPrimary),
        'Explorer reading-form label on secondary panel':
            (AtyafColors.textMuted, AtyafColors.backgroundSecondary),
        'Explorer location metadata on elevated card':
            (AtyafColors.textMuted, AtyafColors.backgroundElevated),
        'Meaning label on elevated card':
            (AtyafColors.meaningPrimary, AtyafColors.backgroundElevated),
        'Detail description on elevated section':
            (AtyafColors.textSecondary, AtyafColors.backgroundElevated),
        'Detail subtitle on elevated section':
            (AtyafColors.textMuted, AtyafColors.backgroundElevated),
        'Development notice on accent surface':
            (AtyafColors.textSecondary, AtyafColors.accentSoft),
        'Arabic reading panel label':
            (AtyafColors.textMuted, AtyafColors.backgroundSecondary),
        'Reference text on reference panel':
            (AtyafColors.referencePrimary, AtyafColors.referenceSurface),
        'Filled button text on primary button':
            (Colors.white, AtyafColors.accentPrimary),
        'Filled button text on pressed primary button':
            (Colors.white, AtyafColors.accentHover),
        'Outlined button text on elevated surface':
            (AtyafColors.accentPrimary, AtyafColors.backgroundElevated),
        'Input hint on filled input surface':
            (AtyafColors.textMuted, AtyafColors.backgroundElevated),
      };

      for (final entry in pairs.entries) {
        expect(
          contrastRatio(entry.value.$1, entry.value.$2),
          greaterThanOrEqualTo(4.5),
          reason: '${entry.key} must meet WCAG AA contrast.',
        );
      }
    });

    test('focus indicator meets WCAG non-text contrast on interactive surfaces', () {
      const surfaces = <String, Color>{
        'primary background': AtyafColors.backgroundPrimary,
        'secondary background': AtyafColors.backgroundSecondary,
        'elevated card': AtyafColors.backgroundElevated,
        'accent panel': AtyafColors.accentSoft,
        'meaning panel': AtyafColors.meaningSurface,
        'transmission panel': AtyafColors.transmissionSurface,
        'reference panel': AtyafColors.referenceSurface,
      };

      for (final entry in surfaces.entries) {
        expect(
          contrastRatio(AtyafColors.focusRing, entry.value),
          greaterThanOrEqualTo(3),
          reason: 'Focus indicator must remain visible on ${entry.key}.',
        );
      }
    });
  });
}
