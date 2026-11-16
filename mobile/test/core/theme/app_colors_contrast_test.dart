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
  });
}
