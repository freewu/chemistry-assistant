import 'dart:async';

import 'package:flutter/material.dart';

import 'l10n/app_i18n.dart';
import 'services/app_tray.dart';
import 'services/app_tray_base.dart';
import 'state/app_appearance.dart';
import 'state/settings_controller.dart';
import 'theme/app_theme.dart';
import 'ui/home_page.dart';

/// 应用根组件：维护全局配色、主题模式与设置控制器。
class ChemistryApp extends StatefulWidget {
  const ChemistryApp({
    super.key,
    this.initialTab = 0,
    this.initialTool,
    this.settings,
  });

  /// 启动时展示的页面：0 元素表，1 工具，2 设置。
  final int initialTab;

  /// 启动时直接打开的工具 id（Web 端 `?tool=molar_mass`）。
  final String? initialTool;

  /// 测试可注入自定义设置（内存存储、固定主题）；为空时自建并读本地配置。
  final SettingsController? settings;

  @override
  State<ChemistryApp> createState() => _ChemistryAppState();
}

class _ChemistryAppState extends State<ChemistryApp>
    with WidgetsBindingObserver {
  late final SettingsController _settings =
      widget.settings ?? SettingsController();
  late final bool _ownsSettings = widget.settings == null;

  /// 上次真正应用到全局入口的明暗，用来判断是否需要通知其他页面。
  Brightness? _appliedBrightness;

  /// 上次应用到全局入口的界面语言。
  AppLanguage? _appliedLanguage;

  AppTray? _tray;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    currentSettings = _settings;
    _settings.addListener(_onSettingsChanged);
    // 本地设置是异步读的：读完再重建一次即可，首帧用默认值。
    _settings.load();
    _syncGlobals();
    final tray = createAppTray(_settings);
    _tray = tray;
    if (tray != null) unawaited(tray.init());
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    WidgetsBinding.instance.removeObserver(this);
    if (currentSettings == _settings) currentSettings = null;
    unawaited(_tray?.dispose());
    _tray = null;
    if (_ownsSettings) _settings.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    // 「跟随系统」时系统换了明暗要跟着换配色。
    if (_settings.themeMode == AppThemeMode.system) _refresh();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    // 「跟随系统」时系统换了语言要跟着换文案。
    if (_settings.language == null) _refresh();
  }

  void _onSettingsChanged() => _refresh();

  /// 全局入口（[AppColors]）已经换成新值，通知已压栈的页面重建。
  ///
  /// 必须在重建自身之前自增，避免在 build 里改 notifier。
  void _refresh() {
    var changed = false;
    final palette = _settings.paletteFor(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    if (palette.brightness != _appliedBrightness) {
      _appliedBrightness = palette.brightness;
      AppColors.apply(palette);
      changed = true;
    }
    final language = _settings.effectiveLanguage(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    if (language != _appliedLanguage) {
      _appliedLanguage = language;
      applyAppLanguage(language);
      changed = true;
    }
    if (changed) appAppearanceRevision.value++;
    if (mounted) setState(() {});
  }

  /// 首帧只切全局入口，不自增版本号。
  void _syncGlobals() {
    final palette = _settings.paletteFor(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    _appliedBrightness = palette.brightness;
    AppColors.apply(palette);
    final language = _settings.effectiveLanguage(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    _appliedLanguage = language;
    applyAppLanguage(language);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _settings.paletteFor(
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    // 全应用的颜色都从全局入口 AppColors 读取，重建前先切好。
    AppColors.apply(palette);

    return MaterialApp(
      title: t.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.of(palette),
      home: HomePage(
        settings: _settings,
        initialTab: widget.initialTab,
        initialTool: widget.initialTool,
      ),
    );
  }
}
