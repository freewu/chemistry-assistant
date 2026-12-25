/// 强酸 / 强碱溶液 pH 计算，纯逻辑，不依赖 Flutter。
///
/// 同时考虑水的电离（25 °C 时 Kw = 1.0 × 10⁻¹⁴），
/// 极稀溶液中也能得到合理结果。
library;

import 'dart:math' as math;

/// 溶液类型。
enum SolutionType {
  /// 强酸（一元，完全电离）。
  strongAcid,

  /// 强碱（一元，完全电离）。
  strongBase,
}

/// 溶液的酸碱性。
enum SolutionNature { acidic, neutral, basic }

/// pH 计算结果。
class PhResult {
  const PhResult({
    required this.hydrogenIon,
    required this.hydroxideIon,
    required this.ph,
    required this.poh,
    required this.nature,
  });

  /// 氢离子浓度（mol/L）。
  final double hydrogenIon;

  /// 氢氧根离子浓度（mol/L）。
  final double hydroxideIon;

  /// pH = -lg c(H⁺)。
  final double ph;

  /// pOH = -lg c(OH⁻)。
  final double poh;

  final SolutionNature nature;
}

/// 水的离子积常数（25 °C）。
const double kWaterIonProduct = 1.0e-14;

/// 计算一元强酸 / 强碱溶液的 pH。
///
/// 浓度必须为大于 0 的有限数，否则返回 null。
PhResult? calculatePh({
  required SolutionType type,
  required double concentration,
}) {
  if (!concentration.isFinite || concentration <= 0) return null;

  // 精确解：c(H⁺)² - c·c(H⁺) - Kw = 0（酸）；碱把 c(H⁺) 换成 c(OH⁻)
  final dominant =
      (concentration +
          math.sqrt(concentration * concentration + 4 * kWaterIonProduct)) /
      2;
  final double h;
  final double oh;
  switch (type) {
    case SolutionType.strongAcid:
      h = dominant;
      oh = kWaterIonProduct / h;
    case SolutionType.strongBase:
      oh = dominant;
      h = kWaterIonProduct / oh;
  }
  final ph = -math.log(h) / math.ln10;
  final poh = -math.log(oh) / math.ln10;
  final SolutionNature nature;
  if (h > oh * (1 + 1e-9)) {
    nature = SolutionNature.acidic;
  } else if (oh > h * (1 + 1e-9)) {
    nature = SolutionNature.basic;
  } else {
    nature = SolutionNature.neutral;
  }
  return PhResult(
    hydrogenIon: h,
    hydroxideIon: oh,
    ph: ph,
    poh: poh,
    nature: nature,
  );
}
