import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gomedical_app/core/theme/app_colors.dart';
import 'package:gomedical_app/core/theme/app_theme.dart';

void main() {
  group('Go Medical brand theme', () {
    test('uses the approved corporate palette', () {
      expect(AppColors.primary, const Color(0xFF0A5E9B));
      expect(AppColors.accent, const Color(0xFF1AAF98));
      expect(AppColors.background, Colors.white);
    });

    test('uses Montserrat for display and support text', () {
      final theme = AppTheme.light;

      expect(theme.textTheme.headlineSmall?.fontFamily, 'Montserrat');
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Montserrat');
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.secondary, AppColors.accent);
    });
  });
}
