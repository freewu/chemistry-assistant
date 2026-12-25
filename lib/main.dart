import 'package:flutter/material.dart';

import 'app.dart';
import 'l10n/app_language.dart';
import 'state/settings_controller.dart';

void main() {
  // 要在读取平台信息之前初始化绑定，否则 Web 上拿不到 platformDispatcher。
  WidgetsFlutterBinding.ensureInitialized();
  // Web 端支持 ?page=elements|tools|settings 直接打开对应页面，
  // ?tool=molar_mass 直接打开工具，?theme=light|dark|system 指定启动主题，
  // ?lang=zh-Hans|en|system 指定启动语言。
  final query = Uri.base.queryParameters;
  final page = query['page'];
  runApp(
    ChemistryApp(
      settings: SettingsController(
        themeMode: AppThemeMode.fromCode(query['theme']) ?? AppThemeMode.system,
        language: query['lang'] == SettingsController.languageSystemCode
            ? null
            : AppLanguage.fromCode(query['lang']) ?? AppLanguage.zhHans,
      ),
      initialTab: switch (page) {
        'tools' => 1,
        'settings' => 2,
        'elements' => 0,
        // 只带 ?tool=xxx 时也直接停在工具页
        _ when query['tool'] != null => 1,
        _ => 0,
      },
      initialTool: query['tool'],
    ),
  );
}
