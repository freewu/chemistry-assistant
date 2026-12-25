import 'ph.dart';

/// 溶液 pH 计算页的界面文案。
class PhStrings {
  const PhStrings();

  String get title => '溶液 pH 计算';
  String get sectionInput => '输入溶液信息';
  String get sectionResult => '计算结果';
  String get concentrationLabel => '溶液浓度';
  String get emptyHint => '输入浓度后自动计算 pH';
  String get phLabel => 'pH';
  String get pohLabel => 'pOH';
  String get hLabel => 'c(H⁺)';
  String get ohLabel => 'c(OH⁻)';
  String get solutionTypeLabel => '溶液类型';
  String get quickLabel => '快速填入浓度';
  String get formulaAcid => 'c(H⁺) = c，pH = −lg c(H⁺)';
  String get formulaBase => 'c(OH⁻) = c，pOH = −lg c(OH⁻)，pH = 14 − pOH';
  String get note => '按 25 °C、Kw = 1.0 × 10⁻¹⁴ 计算，并已考虑水的电离；适用于一元强酸 / 强碱的稀溶液。';
  String get errorInvalid => '请输入大于 0 的浓度';

  String typeLabel(SolutionType type) => switch (type) {
    SolutionType.strongAcid => '一元强酸',
    SolutionType.strongBase => '一元强碱',
  };

  String natureLabel(SolutionNature nature) => switch (nature) {
    SolutionNature.acidic => '酸性',
    SolutionNature.neutral => '中性',
    SolutionNature.basic => '碱性',
  };
}

const PhStrings phStrings = PhStrings();
