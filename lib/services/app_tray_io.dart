import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:nativeapi/nativeapi.dart' show Application;
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../l10n/app_i18n.dart';
import '../state/settings_controller.dart';
import 'app_tray_base.dart';

/// 桌面端托盘实现：创建托盘图标与菜单，并拦截窗口关闭以隐藏到托盘。
AppTray createTray(SettingsController settings) => _DesktopTray(settings);

const int _kRadioGroupAppearance = 1;
const int _kRadioGroupLanguage = 2;

class _DesktopTray implements AppTray {
  _DesktopTray(this._settings);

  final SettingsController _settings;

  TrayIcon? _tray;
  Menu? _menu;
  Window? _window;
  ListenerId? _trayListener;
  ListenerId? _windowListener;
  bool _disposed = false;

  AppStrings get _strings => AppStrings.of(
    _settings.language ??
        AppLanguage.fromLocale(PlatformDispatcher.instance.locale),
  );

  @override
  Future<void> init() async {
    if (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux) return;
    try {
      final tray = TrayIcon.create();
      if (tray == null) return;
      _tray = tray;
      final icon = ImageAsset.fromAsset('assets/icons/tray_icon.png');
      if (icon != null) tray.icon = icon;
      tray.setTooltip(_strings.appTitle);
      _trayListener = tray.addListener(_onTrayEvent);
      tray.setContextMenuTrigger(ContextMenuTrigger.rightClicked);
      _rebuildMenu();

      final window = WindowManager.instance.getCurrent();
      if (window != null) {
        _window = window;
        _windowListener = window.addListener(_onWindowEvent);
      }
      _settings.addListener(_onSettingsChanged);
    } catch (error, stack) {
      debugPrint('system tray init failed: $error\n$stack');
    }
  }

  void _onSettingsChanged() {
    if (_disposed) return;
    _rebuildMenu();
    _tray?.setTooltip(_strings.appTitle);
  }

  void _rebuildMenu() {
    final tray = _tray;
    if (tray == null || _disposed) return;
    try {
      final strings = _strings;
      final menu = Menu.create();
      if (menu == null) return;

      menu.addItem(_item(strings.trayShow, MenuItemType.normal, _showWindow));
      menu.addSeparator();

      final appearanceMenu = Menu.create();
      if (appearanceMenu != null) {
        for (final mode in AppThemeMode.values) {
          final label = switch (mode) {
            AppThemeMode.system => strings.themeSystem,
            AppThemeMode.light => strings.themeLight,
            AppThemeMode.dark => strings.themeDark,
          };
          appearanceMenu.addItem(
            _radioItem(
              label,
              group: _kRadioGroupAppearance,
              checked: _settings.themeMode == mode,
              onTap: () => unawaited(_settings.setThemeMode(mode)),
            ),
          );
        }
        final parent = MenuItem.createWithLabelAndType(
          strings.trayAppearance,
          MenuItemType.submenu,
        );
        if (parent != null) {
          parent.submenu = appearanceMenu;
          menu.addItem(parent);
        }
      }

      final languageMenu = Menu.create();
      if (languageMenu != null) {
        final options = <({String label, AppLanguage? value})>[
          (label: strings.languageSystem, value: null),
          (label: strings.languageChinese, value: AppLanguage.zhHans),
          (label: strings.languageEnglish, value: AppLanguage.en),
        ];
        for (final option in options) {
          languageMenu.addItem(
            _radioItem(
              option.label,
              group: _kRadioGroupLanguage,
              checked: _settings.language == option.value,
              onTap: () => unawaited(_settings.setLanguage(option.value)),
            ),
          );
        }
        final parent = MenuItem.createWithLabelAndType(
          strings.trayLanguage,
          MenuItemType.submenu,
        );
        if (parent != null) {
          parent.submenu = languageMenu;
          menu.addItem(parent);
        }
      }

      menu.addSeparator();
      menu.addItem(_item(strings.trayExit, MenuItemType.normal, _quit));
      _menu = menu;
      tray.setContextMenu(menu);
    } catch (error, stack) {
      debugPrint('system tray menu failed: $error\n$stack');
    }
  }

  MenuItem? _item(String label, MenuItemType type, VoidCallback onTap) {
    final item = MenuItem.createWithLabelAndType(label, type);
    if (item == null) return null;
    item.addListener((event) {
      if (event is MenuItemClickedEvent) onTap();
    });
    return item;
  }

  MenuItem? _radioItem(
    String label, {
    required int group,
    required bool checked,
    required VoidCallback onTap,
  }) {
    final item = _item(label, MenuItemType.radio, onTap);
    if (item == null) return null;
    item.radioGroup = group;
    item.state = checked ? MenuItemState.checked : MenuItemState.unchecked;
    return item;
  }

  void _onTrayEvent(TrayIconEvent event) {
    if (_disposed) return;
    switch (event) {
      case TrayIconClickedEvent():
      case TrayIconDoubleClickedEvent():
        _showWindow();
      case TrayIconRightClickedEvent():
        break;
    }
  }

  void _onWindowEvent(WindowEvent event) {
    if (event is WindowCloseRequestedEvent) {
      // 关闭窗口时隐藏到托盘，而不是退出应用。
      event.request.cancel();
      _window?.hide();
    }
  }

  void _showWindow() {
    final window = _window ?? WindowManager.instance.getCurrent();
    _window = window;
    if (window == null) return;
    if (window.isMinimized) window.restore();
    window.show();
    window.focus();
  }

  Future<void> _quit() async {
    _disposed = true;
    _settings.removeListener(_onSettingsChanged);
    final window = _window;
    final listener = _windowListener;
    if (window != null && listener != null) window.removeListener(listener);
    _windowListener = null;
    await _settings.flushDrafts();
    _tray?.dispose();
    _tray = null;
    _menu?.dispose();
    _menu = null;
    Application.instance.quit(0);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _settings.removeListener(_onSettingsChanged);
    final window = _window;
    final listener = _windowListener;
    if (window != null && listener != null) window.removeListener(listener);
    _windowListener = null;
    final tray = _tray;
    final trayListener = _trayListener;
    if (tray != null && trayListener != null) {
      tray.removeListener(trayListener);
    }
    _trayListener = null;
    if (tray != null) tray.dispose();
    _tray = null;
    _menu?.dispose();
    _menu = null;
  }
}
