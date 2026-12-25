/// 溶液浓度相关计算，纯逻辑，不依赖 Flutter。
library;

/// 溶液浓度工具的三种计算模式。
enum ConcentrationMode {
  /// 由溶质质量、摩尔质量与溶液体积求物质的量浓度。
  molarity,

  /// 由溶质质量与溶液质量求溶质质量分数。
  massFraction,

  /// 稀释前后溶质的物质的量不变：c1V1 = c2V2。
  dilution,
}

/// 物质的量浓度计算结果。
class MolarityResult {
  const MolarityResult({required this.moles, required this.molarity});

  /// 溶质的物质的量（mol）。
  final double moles;

  /// 物质的量浓度（mol/L）。
  final double molarity;

  /// 溶液体积（L）。
  double get volumeLiters => moles == 0 ? 0 : moles / molarity;
}

/// 质量分数计算结果。
class MassFractionResult {
  const MassFractionResult({
    required this.soluteMass,
    required this.solutionMass,
    required this.percent,
  });

  final double soluteMass;
  final double solutionMass;

  /// 溶质质量分数（0 ~ 100）。
  final double percent;

  /// 溶剂质量（g）。
  double get solventMass => solutionMass - soluteMass;
}

/// 稀释计算结果。
class DilutionResult {
  const DilutionResult({
    required this.initialMolarity,
    required this.initialVolumeMl,
    required this.finalMolarity,
    required this.finalVolumeMl,
  });

  final double initialMolarity;
  final double initialVolumeMl;
  final double finalMolarity;
  final double finalVolumeMl;

  /// 需要加入的溶剂体积（mL）；为负表示需要浓缩。
  double get addedVolumeMl => finalVolumeMl - initialVolumeMl;
}

/// 计算物质的量浓度：c = n / V = m / (M · V)。
///
/// 参数必须为正数，否则返回 null。
MolarityResult? calculateMolarity({
  required double soluteMassGrams,
  required double molarMass,
  required double volumeMl,
}) {
  if (!soluteMassGrams.isFinite ||
      !molarMass.isFinite ||
      !volumeMl.isFinite ||
      soluteMassGrams <= 0 ||
      molarMass <= 0 ||
      volumeMl <= 0) {
    return null;
  }
  final moles = soluteMassGrams / molarMass;
  final liters = volumeMl / 1000;
  return MolarityResult(moles: moles, molarity: moles / liters);
}

/// 计算溶质质量分数：w = m(溶质) / m(溶液) × 100%。
///
/// 溶质质量必须小于溶液质量（否则溶质无法完全溶解），否则返回 null。
MassFractionResult? calculateMassFraction({
  required double soluteMassGrams,
  required double solutionMassGrams,
}) {
  if (!soluteMassGrams.isFinite ||
      !solutionMassGrams.isFinite ||
      soluteMassGrams <= 0 ||
      solutionMassGrams <= 0 ||
      soluteMassGrams >= solutionMassGrams) {
    return null;
  }
  return MassFractionResult(
    soluteMass: soluteMassGrams,
    solutionMass: solutionMassGrams,
    percent: soluteMassGrams / solutionMassGrams * 100,
  );
}

/// 稀释计算：c1V1 = c2V2，求稀释后体积 V2。
///
/// 三个已知量都必须大于 0，否则返回 null。
DilutionResult? calculateDilution({
  required double initialMolarity,
  required double initialVolumeMl,
  required double finalMolarity,
}) {
  if (!initialMolarity.isFinite ||
      !initialVolumeMl.isFinite ||
      !finalMolarity.isFinite ||
      initialMolarity <= 0 ||
      initialVolumeMl <= 0 ||
      finalMolarity <= 0) {
    return null;
  }
  final finalVolume = initialMolarity * initialVolumeMl / finalMolarity;
  return DilutionResult(
    initialMolarity: initialMolarity,
    initialVolumeMl: initialVolumeMl,
    finalMolarity: finalMolarity,
    finalVolumeMl: finalVolume,
  );
}
