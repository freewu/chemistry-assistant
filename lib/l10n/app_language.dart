import 'package:flutter/widgets.dart';

/// 应用支持的语言。
///
/// 当前提供简体中文与英文；`system` 不是一种语言，由设置里的
/// `language == null` 表示，按系统语言从 [fromLocale] 解析。
enum AppLanguage {
  zhHans('zh-Hans', '简体中文', 'Chinese (Simplified)', 'zh', 'CN'),
  en('en', 'English', 'English', 'en', 'US');

  const AppLanguage(
    this.code,
    this.nativeLabel,
    this.englishLabel,
    this.languageCode,
    this.countryCode,
  );

  /// 持久化与深链参数（如 `?lang=en`）使用的稳定标识。
  final String code;

  /// 语言自身的名称，语言选择器里使用。
  final String nativeLabel;

  /// 英文名称。
  final String englishLabel;

  final String languageCode;
  final String countryCode;

  Locale get locale => Locale(languageCode, countryCode);

  /// 按系统 Locale 选择界面语言：中文环境用简体中文，其余用英文。
  static AppLanguage fromLocale(Locale? locale) {
    final code = locale?.languageCode.toLowerCase();
    if (code == 'zh') return zhHans;
    if (code == 'en') return en;
    return en;
  }

  /// 解析持久化 / 深链里的语言代码；无法识别时返回 null。
  static AppLanguage? fromCode(String? code) {
    if (code == null) return null;
    switch (code.trim().toLowerCase()) {
      case 'zh':
      case 'zh-hans':
      case 'zh_hans':
      case 'zh-cn':
      case 'zh_cn':
        return zhHans;
      case 'en':
      case 'en-us':
      case 'en_us':
      case 'en-gb':
      case 'en_gb':
        return en;
      default:
        return null;
    }
  }
}
