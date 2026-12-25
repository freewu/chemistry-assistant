import 'app_language.dart';
import 'app_strings.dart';

export 'app_language.dart';
export 'app_strings.dart';

/// 当前界面使用的语言（全局入口，和 `AppColors` 一样）。
AppLanguage _language = AppLanguage.zhHans;

/// 当前生效的界面语言。
AppLanguage get appLanguage => _language;

/// 切换界面语言；由 [ChemistryApp] 在设置 / 系统语言变化时调用。
void applyAppLanguage(AppLanguage language) {
  _language = language;
}

/// 当前语言的全局文案入口。
AppStrings get t => AppStrings.of(_language);
