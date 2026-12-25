import 'package:flutter/foundation.dart';

import '../state/settings_controller.dart';
import 'app_tray_base.dart';
import 'app_tray_stub.dart' if (dart.library.io) 'app_tray_io.dart' as impl;

/// 在桌面端创建系统托盘；Web、移动端与测试环境返回 null。
AppTray? createAppTray(SettingsController settings) {
  if (kIsWeb) return null;
  if (const bool.fromEnvironment('FLUTTER_TEST')) return null;
  if (defaultTargetPlatform != TargetPlatform.windows &&
      defaultTargetPlatform != TargetPlatform.macOS &&
      defaultTargetPlatform != TargetPlatform.linux) {
    return null;
  }
  return impl.createTray(settings);
}
