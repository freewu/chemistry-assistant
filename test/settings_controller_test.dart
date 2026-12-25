import 'package:chemistry_assistant/data/elements.dart';
import 'package:chemistry_assistant/l10n/app_language.dart';
import 'package:chemistry_assistant/state/settings_controller.dart';
import 'package:chemistry_assistant/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_settings_store.dart';

void main() {
  test('设置读写与恢复', () async {
    final store = MemorySettingsStore();
    final controller = SettingsController(store: store);

    await controller.setThemeMode(AppThemeMode.dark);
    await controller.setPeriodicViewMode(PeriodicViewMode.temperature);
    await controller.setPinnedLimit(4);
    for (final id in ['molar_mass', 'equation', 'mole', 'ph']) {
      expect(await controller.togglePinned(id), isTrue);
    }
    expect(await controller.togglePinned('gas_law'), isFalse);
    expect(controller.pinnedFull, isTrue);
    expect(controller.pinnedSlotsLeft, 0);

    controller.setToolDraftValue('molar_mass', 'formula', 'H2O');
    await controller.flushDrafts();

    final restored = SettingsController(store: store);
    await restored.load();
    expect(restored.themeMode, AppThemeMode.dark);
    expect(restored.periodicViewMode, PeriodicViewMode.temperature);
    expect(restored.pinnedLimit, 4);
    expect(restored.pinnedTools, ['molar_mass', 'equation', 'mole', 'ph']);
    expect(restored.toolDraftOf('molar_mass'), {'formula': 'H2O'});
    controller.dispose();
    restored.dispose();
  });

  test('语言读写与恢复', () async {
    final store = MemorySettingsStore();
    final controller = SettingsController(store: store);
    expect(controller.language, AppLanguage.zhHans);
    expect(
      controller.effectiveLanguage(const Locale('en', 'US')),
      AppLanguage.zhHans,
    );

    await controller.setLanguage(AppLanguage.en);
    expect(store.values['language'], 'en');
    expect(
      controller.effectiveLanguage(const Locale('zh', 'CN')),
      AppLanguage.en,
    );

    final restored = SettingsController(store: store);
    await restored.load();
    expect(restored.language, AppLanguage.en);

    await restored.setLanguage(null);
    expect(store.values['language'], SettingsController.languageSystemCode);
    expect(restored.language, isNull);
    expect(
      restored.effectiveLanguage(const Locale('zh', 'CN')),
      AppLanguage.zhHans,
    );
    expect(
      restored.effectiveLanguage(const Locale('en', 'US')),
      AppLanguage.en,
    );

    final followSystem = SettingsController(store: store);
    await followSystem.load();
    expect(followSystem.language, isNull);
    controller.dispose();
    restored.dispose();
    followSystem.dispose();
  });

  test('置顶上限调整与裁减', () async {
    final store = MemorySettingsStore();
    final controller = SettingsController(store: store);
    expect(controller.pinnedLimit, SettingsController.defaultPinnedTools);
    for (final id in ['a', 'b', 'c']) {
      await controller.togglePinned(id);
    }
    await controller.setPinnedLimit(2);
    expect(controller.pinnedLimit, 2);
    expect(controller.pinnedTools, ['a', 'b']);
    await controller.setPinnedLimit(99);
    expect(controller.pinnedLimit, SettingsController.maxPinnedTools);
    await controller.setPinnedLimit(-1);
    expect(controller.pinnedLimit, SettingsController.minPinnedTools);
    expect(await controller.togglePinned('a'), isTrue);
    expect(controller.isPinned('a'), isFalse);
    controller.dispose();
  });

  test('草稿增删清空', () async {
    final store = MemorySettingsStore();
    final controller = SettingsController(store: store);
    controller.setToolDraftValue('molar_mass', 'formula', 'H2O');
    controller.setToolDraftValue('molar_mass', 'other', 'x');
    expect(controller.toolDraftOf('molar_mass').length, 2);

    controller.setToolDraftValue('molar_mass', 'other', null);
    expect(controller.toolDraftOf('molar_mass'), {'formula': 'H2O'});
    await controller.flushDrafts();
    expect(store.values['tool.molar_mass'], '{"formula":"H2O"}');

    await controller.clearToolDraft('molar_mass');
    expect(controller.toolDraftOf('molar_mass'), isEmpty);
    expect(store.values['tool.molar_mass'], '');

    controller.setToolDraftValue('equation', 'equation', 'H2 + O2 -> H2O');
    await controller.clearAllToolDrafts();
    expect(controller.toolDrafts, isEmpty);
    controller.dispose();
  });

  test('主题对应配色', () {
    final controller = SettingsController(store: MemorySettingsStore());
    expect(controller.paletteFor(Brightness.dark), same(kDarkPalette));
    expect(controller.paletteFor(Brightness.light), same(kLightPalette));

    controller.themeMode = AppThemeMode.light;
    expect(controller.paletteFor(Brightness.dark), same(kLightPalette));

    controller.themeMode = AppThemeMode.dark;
    expect(controller.paletteFor(Brightness.light), same(kDarkPalette));
    controller.dispose();
  });
}
