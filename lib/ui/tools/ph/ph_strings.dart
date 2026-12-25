import '../../../l10n/app_i18n.dart';
import 'ph.dart';

/// 溶液 pH 计算页的界面文案。
class PhStrings {
  PhStrings(this.language);

  final AppLanguage language;

  bool get _en => language == AppLanguage.en;

  String _l(String zh, String en) => _en ? en : zh;

  String get title => _l('溶液 pH 计算', 'Solution pH Calculator');
  String get sectionInput => _l('输入溶液信息', 'Solution');
  String get sectionResult => _l('计算结果', 'Result');
  String get concentrationLabel => _l('溶液浓度', 'Concentration');
  String get emptyHint =>
      _l('输入浓度后自动计算 pH', 'Enter a concentration to calculate pH');
  String get phLabel => 'pH';
  String get pohLabel => 'pOH';
  String get hLabel => 'c(H⁺)';
  String get ohLabel => 'c(OH⁻)';
  String get solutionTypeLabel => _l('溶液类型', 'Solution type');
  String get quickLabel => _l('快速填入浓度', 'Quick concentrations');
  String get formulaAcid =>
      _l('c(H⁺) = c，pH = −lg c(H⁺)', 'c(H⁺) = c, pH = −lg c(H⁺)');
  String get formulaBase => _l(
    'c(OH⁻) = c，pOH = −lg c(OH⁻)，pH = 14 − pOH',
    'c(OH⁻) = c, pOH = −lg c(OH⁻), pH = 14 − pOH',
  );
  String get note => _l(
    '按 25 °C、Kw = 1.0 × 10⁻¹⁴ 计算，并已考虑水的电离；适用于一元强酸 / 强碱的稀溶液。',
    'Calculated at 25 °C with Kw = 1.0 × 10⁻¹⁴ including water autoionization; for dilute monoprotic strong acid / base solutions.',
  );
  String get errorInvalid =>
      _l('请输入大于 0 的浓度', 'Enter a concentration greater than 0');

  String typeLabel(SolutionType type) => switch (type) {
    SolutionType.strongAcid => _l('一元强酸', 'Strong monoprotic acid'),
    SolutionType.strongBase => _l('一元强碱', 'Strong monoprotic base'),
  };

  String natureLabel(SolutionNature nature) => switch (nature) {
    SolutionNature.acidic => _l('酸性', 'Acidic'),
    SolutionNature.neutral => _l('中性', 'Neutral'),
    SolutionNature.basic => _l('碱性', 'Basic'),
  };
}

PhStrings get phStrings => PhStrings(appLanguage);
