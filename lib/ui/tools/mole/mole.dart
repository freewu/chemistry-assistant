/// 物质的量换算，纯逻辑，不依赖 Flutter。
///
/// 核心关系：n = m / M = N / NA = V / Vm（标准状况下 Vm ≈ 22.4 L/mol）。
library;

/// 已知量的类型。
enum MoleKnown {
  /// 质量 m（g）。
  mass,

  /// 物质的量 n（mol）。
  amount,

  /// 微粒数 N。
  particles,

  /// 标准状况下气体体积 V（L）。
  gasVolume,
}

/// 阿伏加德罗常数（mol⁻¹）。
const double kAvogadro = 6.02214076e23;

/// 标准状况（0 °C、101 kPa）下的气体摩尔体积（L/mol），中学教材常用 22.4。
const double kMolarGasVolume = 22.4;

/// 物质的量换算结果。
class MoleResult {
  const MoleResult({
    required this.moles,
    required this.massGrams,
    required this.particles,
    required this.gasVolumeLiters,
    required this.molarMass,
  });

  /// 物质的量（mol）。
  final double moles;

  /// 质量（g）。
  final double massGrams;

  /// 微粒数。
  final double particles;

  /// 标准状况下气体体积（L）。
  final double gasVolumeLiters;

  /// 摩尔质量（g/mol）。
  final double molarMass;
}

/// 已知某一项求其余三项。
///
/// [value] 为已知量的数值，[molarMass] 必须大于 0；参数非法时返回 null。
MoleResult? convertMole({
  required MoleKnown known,
  required double value,
  required double molarMass,
}) {
  if (!value.isFinite || !molarMass.isFinite || value <= 0 || molarMass <= 0) {
    return null;
  }
  final double moles;
  switch (known) {
    case MoleKnown.mass:
      moles = value / molarMass;
    case MoleKnown.amount:
      moles = value;
    case MoleKnown.particles:
      moles = value / kAvogadro;
    case MoleKnown.gasVolume:
      moles = value / kMolarGasVolume;
  }
  return MoleResult(
    moles: moles,
    massGrams: moles * molarMass,
    particles: moles * kAvogadro,
    gasVolumeLiters: moles * kMolarGasVolume,
    molarMass: molarMass,
  );
}
