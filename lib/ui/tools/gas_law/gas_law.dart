/// 理想气体状态方程 PV = nRT，纯逻辑，不依赖 Flutter。
library;

/// 气体常数 R（kPa·L/(mol·K)）。
const double kGasConstant = 8.314462618;

/// 待求的物理量。
enum GasUnknown {
  /// 求体积 V（L）。
  volume,

  /// 求物质的量 n（mol）。
  amount,

  /// 求压强 P（kPa）。
  pressure,

  /// 求温度 T（°C）。
  temperature,
}

/// 理想气体计算结果（四项全部给出）。
class GasResult {
  const GasResult({
    required this.pressureKpa,
    required this.volumeLiters,
    required this.amountMol,
    required this.temperatureCelsius,
  });

  final double pressureKpa;
  final double volumeLiters;
  final double amountMol;
  final double temperatureCelsius;

  /// 热力学温度（K）。
  double get temperatureKelvin => temperatureCelsius + 273.15;
}

/// 按 `PV = nRT` 求未知量；参数不合法时返回 null。
///
/// 待求的量对应的输入值会被忽略；其余三个已知量必须为正，
/// 温度不能低于绝对零度（-273.15 °C）。
GasResult? solveGasLaw({
  required GasUnknown unknown,
  required double pressureKpa,
  required double volumeLiters,
  required double amountMol,
  required double temperatureCelsius,
}) {
  final kelvin = temperatureCelsius + 273.15;
  bool valid(double value) => value.isFinite && value > 0;

  switch (unknown) {
    case GasUnknown.volume:
      if (!valid(pressureKpa) ||
          !valid(amountMol) ||
          !valid(kelvin) ||
          !temperatureCelsius.isFinite) {
        return null;
      }
      final v = amountMol * kGasConstant * kelvin / pressureKpa;
      return GasResult(
        pressureKpa: pressureKpa,
        volumeLiters: v,
        amountMol: amountMol,
        temperatureCelsius: temperatureCelsius,
      );
    case GasUnknown.amount:
      if (!valid(pressureKpa) ||
          !valid(volumeLiters) ||
          !valid(kelvin) ||
          !temperatureCelsius.isFinite) {
        return null;
      }
      final n = pressureKpa * volumeLiters / (kGasConstant * kelvin);
      return GasResult(
        pressureKpa: pressureKpa,
        volumeLiters: volumeLiters,
        amountMol: n,
        temperatureCelsius: temperatureCelsius,
      );
    case GasUnknown.pressure:
      if (!valid(volumeLiters) ||
          !valid(amountMol) ||
          !valid(kelvin) ||
          !temperatureCelsius.isFinite) {
        return null;
      }
      final p = amountMol * kGasConstant * kelvin / volumeLiters;
      return GasResult(
        pressureKpa: p,
        volumeLiters: volumeLiters,
        amountMol: amountMol,
        temperatureCelsius: temperatureCelsius,
      );
    case GasUnknown.temperature:
      if (!valid(pressureKpa) || !valid(volumeLiters) || !valid(amountMol)) {
        return null;
      }
      final tKelvin = pressureKpa * volumeLiters / (amountMol * kGasConstant);
      return GasResult(
        pressureKpa: pressureKpa,
        volumeLiters: volumeLiters,
        amountMol: amountMol,
        temperatureCelsius: tKelvin - 273.15,
      );
  }
}

/// 标准状况（0 °C、101.325 kPa）下 1 mol 理想气体的体积（L），约 22.414。
double standardMolarVolume() => 1 * kGasConstant * 273.15 / 101.325;
