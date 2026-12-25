import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/app_appearance.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import 'periodic_table/periodic_page.dart';
import 'settings_page.dart';
import 'tools/tools_tab.dart';

/// 应用主框架：元素表 / 工具 / 设置三个页面，桌面端用侧边导航栏，
/// 移动端用底部导航栏，用 [IndexedStack] 保持各页面状态。
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.settings,
    this.initialTab = 0,
    this.initialTool,
  });

  /// 设置控制器，设置页直接读写它。
  final SettingsController settings;

  /// 初始页面：0 元素表，1 工具，2 设置。
  final int initialTab;

  /// 启动时直接打开的工具 id（Web 端 `?tool=molar_mass`）。
  final String? initialTool;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with AppAppearanceAware {
  late int _index = widget.initialTab.clamp(0, 2);

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 940;
        final body = IndexedStack(
          index: _index,
          children: [
            const PeriodicPage(),
            ToolsTab(initialTool: widget.initialTool, active: _index == 1),
            SettingsPage(controller: widget.settings),
          ],
        );

        if (wide) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  NavigationRail(
                    backgroundColor: AppColors.surface,
                    selectedIndex: _index,
                    onDestinationSelected: _select,
                    labelType: NavigationRailLabelType.all,
                    selectedIconTheme: IconThemeData(color: AppColors.primary),
                    unselectedIconTheme: IconThemeData(
                      color: AppColors.textSecondary,
                    ),
                    selectedLabelTextStyle: TextStyle(
                      color: AppColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelTextStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    indicatorColor: AppColors.primary.withValues(alpha: 0.15),
                    leading: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: _Logo(),
                    ),
                    destinations: [
                      NavigationRailDestination(
                        icon: const Icon(Icons.science_outlined),
                        selectedIcon: const Icon(Icons.science_rounded),
                        label: Text(t.navElements),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.apps_outlined),
                        selectedIcon: const Icon(Icons.apps_rounded),
                        label: Text(t.navTools),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: const Icon(Icons.settings_rounded),
                        label: Text(t.navSettings),
                      ),
                    ],
                  ),
                  Container(width: 1, color: AppColors.outline),
                  Expanded(child: body),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(child: body),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            height: 62,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.science_outlined),
                selectedIcon: const Icon(Icons.science_rounded),
                label: t.navElements,
              ),
              NavigationDestination(
                icon: const Icon(Icons.apps_outlined),
                selectedIcon: const Icon(Icons.apps_rounded),
                label: t.navTools,
              ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings_rounded),
                label: t.navSettings,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
      ),
      child: Icon(Icons.science_rounded, size: 20, color: AppColors.onPrimary),
    );
  }
}
