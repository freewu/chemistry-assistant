import 'package:chemistry_assistant/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const themeColor = Color(0xFF745399);

  test('深浅配色统一使用主题色 #745399', () {
    expect(kDarkPalette.primary, themeColor);
    expect(kLightPalette.primary, themeColor);
    expect(kDarkPalette.onPrimary, Colors.white);
    expect(kLightPalette.onPrimary, Colors.white);
    expect(kDarkPalette.curvePalette.first, themeColor);
    expect(kLightPalette.curvePalette.first, themeColor);
  });

  test('AppTheme 的 ColorScheme 使用主题色', () {
    expect(AppTheme.of(kDarkPalette).colorScheme.primary, themeColor);
    expect(AppTheme.of(kLightPalette).colorScheme.primary, themeColor);
  });
}
