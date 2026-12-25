import '../state/settings_controller.dart';
import 'app_tray_base.dart';

/// 非桌面平台没有系统托盘，直接返回 null。
AppTray? createTray(SettingsController settings) => null;
