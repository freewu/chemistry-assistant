import 'package:flutter/material.dart';

import '../../l10n/app_i18n.dart';
import '../../state/app_appearance.dart';

/// 一张工具卡片的三段文案（简体中文 / 英文）：名称、卖点、说明。
@immutable
class ToolText {
  const ToolText({
    required this.zhName,
    required this.zhTagline,
    required this.zhDescription,
    required this.enName,
    required this.enTagline,
    required this.enDescription,
  });

  final String zhName;
  final String zhTagline;
  final String zhDescription;
  final String enName;
  final String enTagline;
  final String enDescription;

  String name(AppLanguage language) =>
      language == AppLanguage.en ? enName : zhName;

  String tagline(AppLanguage language) =>
      language == AppLanguage.en ? enTagline : zhTagline;

  String description(AppLanguage language) =>
      language == AppLanguage.en ? enDescription : zhDescription;
}

/// 工具页里一张「应用卡片」的元数据。
///
/// 每个工具在自己的 `defined.dart` 里声明一份（如 `molar_mass/defined.dart`），
/// 由 `tool_catalog.dart` 汇总成 [kTools]。
class ToolInfo {
  const ToolInfo({
    required this.id,
    required this.text,
    required this.icon,
    required this.color,
    required this.builder,
  });

  /// 深链参数（`?tool=molar_mass`），同时是草稿与测试的稳定标识。
  final String id;

  /// 卡片文案。
  final ToolText text;

  final IconData icon;
  final Color color;

  /// 打开工具页面的构造器。
  final WidgetBuilder builder;

  String get name => text.name(appLanguage);
  String get tagline => text.tagline(appLanguage);
  String get description => text.description(appLanguage);

  /// 打开工具页面：外面包一层 [ListenableBuilder] 监听
  /// [appAppearanceRevision]，切主题后已压栈的页面也会重建。
  WidgetBuilder get pageBuilder =>
      (context) => ListenableBuilder(
        listenable: appAppearanceRevision,
        builder: (context, _) => builder(context),
      );
}
