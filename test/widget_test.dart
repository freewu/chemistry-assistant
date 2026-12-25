import 'package:chemistry_assistant/app.dart';
import 'package:chemistry_assistant/l10n/app_i18n.dart';
import 'package:chemistry_assistant/state/settings_controller.dart';
import 'package:chemistry_assistant/theme/app_theme.dart';
import 'package:chemistry_assistant/ui/tools/molar_mass/molar_mass_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_settings_store.dart';

void main() {
  testWidgets('三 tab 导航、元素表搜索 / 详情 / 默写、工具置顶与设置切换', (tester) async {
    final controller = SettingsController(store: MemorySettingsStore());
    addTearDown(controller.dispose);

    await tester.pumpWidget(ChemistryApp(settings: controller));
    await tester.pumpAndSettle();

    // 默认进入元素表
    expect(find.text(t.periodicTitle), findsOneWidget);
    expect(find.byKey(const Key('element-tile-1')), findsOneWidget);
    expect(find.byKey(const Key('element-tile-118')), findsOneWidget);

    // 切换列表视图并搜索“氧”
    await tester.tap(find.byKey(const Key('periodic-toggle-view')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('periodic-search')), '氧');
    await tester.pumpAndSettle();
    expect(find.text(t.searchCount(1)), findsOneWidget);
    expect(find.byKey(const Key('element-list-8')), findsOneWidget);

    // 点开元素详情：面板从右侧贴边弹出并可关闭
    await tester.tap(find.byKey(const Key('element-list-8')));
    await tester.pumpAndSettle();
    final panelRect = tester.getRect(
      find.byKey(const Key('element-detail-panel')),
    );
    expect(panelRect.right, closeTo(800, 0.01));
    expect(panelRect.width, closeTo(420, 0.01));
    expect(panelRect.height, closeTo(600, 0.01));
    expect(find.text(t.elementDetailTitle), findsOneWidget);
    expect(find.text(t.elementPropertiesTitle), findsOneWidget);
    expect(find.text('氧'), findsWidgets);
    await tester.tap(find.byTooltip(t.close));
    await tester.pumpAndSettle();
    expect(find.text(t.elementDetailTitle), findsNothing);

    // 清空搜索、回到表格视图并进入默写模式
    await tester.enterText(find.byKey(const Key('periodic-search')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('periodic-toggle-view')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('periodic-toggle-quiz')));
    await tester.pumpAndSettle();
    expect(find.text(t.quizProgress(0, 118)), findsOneWidget);
    await tester.tap(find.byKey(const Key('element-tile-1')));
    await tester.pumpAndSettle();
    expect(find.text(t.quizProgress(1, 118)), findsOneWidget);
    await tester.tap(find.byKey(const Key('quiz-reset')));
    await tester.pumpAndSettle();
    expect(find.text(t.quizProgress(0, 118)), findsOneWidget);
    await tester.tap(find.byKey(const Key('periodic-toggle-quiz')));
    await tester.pumpAndSettle();

    // 切换到工具页：置顶并打开摩尔质量工具
    await tester.tap(find.text(t.navTools));
    await tester.pumpAndSettle();
    expect(find.text(molarMassStrings.title), findsOneWidget);
    await tester.tap(find.byKey(const Key('tool-pin-molar_mass')));
    await tester.pumpAndSettle();
    expect(controller.isPinned('molar_mass'), isTrue);
    expect(find.text(t.toolsPinned), findsOneWidget);

    await tester.tap(find.text(molarMassStrings.title));
    await tester.pumpAndSettle();
    expect(find.text(molarMassStrings.sectionInput), findsOneWidget);
    expect(find.text(molarMassStrings.molarMassLabel), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(t.toolsPinned), findsOneWidget);

    // 切换到设置页并切换主题模式
    await tester.tap(find.text(t.navSettings));
    await tester.pumpAndSettle();
    expect(find.text(t.settingsAppearance), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings-theme-light')));
    await tester.pumpAndSettle();
    expect(controller.themeMode, AppThemeMode.light);
    expect(AppColors.active.isDark, isFalse);
    await tester.tap(find.byKey(const Key('settings-theme-dark')));
    await tester.pumpAndSettle();
    expect(controller.themeMode, AppThemeMode.dark);
    expect(AppColors.active.isDark, isTrue);

    // 切换语言：界面文案立即变为英文
    await tester.tap(find.byKey(const Key('settings-language-en')));
    await tester.pumpAndSettle();
    expect(controller.language, AppLanguage.en);
    expect(appLanguage, AppLanguage.en);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text(t.settingsTitle), findsWidgets);
    await tester.tap(find.byKey(const Key('settings-language-zhHans')));
    await tester.pumpAndSettle();
    expect(controller.language, AppLanguage.zhHans);
    expect(appLanguage, AppLanguage.zhHans);
    expect(find.text(t.settingsLanguage), findsOneWidget);
  });

  testWidgets('深链直接打开工具页并进入指定工具', (tester) async {
    final controller = SettingsController(store: MemorySettingsStore());
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      ChemistryApp(
        settings: controller,
        initialTab: 1,
        initialTool: 'molar_mass',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(molarMassStrings.title), findsWidgets);
    expect(find.text(molarMassStrings.sectionInput), findsOneWidget);
    expect(find.text(molarMassStrings.emptyHint), findsNothing);
  });
}
