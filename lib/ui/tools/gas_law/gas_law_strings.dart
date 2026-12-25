import 'gas_law.dart';

/// 理想气体状态方程页的界面文案。
class GasLawStrings {
  const GasLawStrings();

  String get title => '理想气体状态方程';
  String get sectionInput => '输入已知量';
  String get sectionResult => '计算结果';
  String get pressureLabel => '压强 P';
  String get volumeLabel => '体积 V';
  String get amountLabel => '物质的量 n';
  String get temperatureLabel => '温度 t';
  String get unknownBadge => '待求';
  String get emptyHint => '填写三个已知量后自动求解';
  String get resultPressure => '压强 P';
  String get resultVolume => '体积 V';
  String get resultAmount => '物质的量 n';
  String get resultTemperature => '温度 t';
  String get temperatureKelvinLabel => '热力学温度 T';
  String get formula => 'PV = nRT';
  String get errorInvalid => '已知量必须大于 0（待求量除外）';
  String get errorTemperature => '温度必须高于 -273.15 °C（绝对零度）';
  String get note => 'R = 8.314 kPa·L/(mol·K)，温度需用热力学温度 T(K) = t(°C) + 273.15。';
  String get noteIdeal => '理想气体模型忽略了分子本身的体积与分子间作用力，在高温低压下更接近真实气体。';

  String unknownLabel(GasUnknown unknown) => switch (unknown) {
    GasUnknown.volume => '求体积 V',
    GasUnknown.amount => '求物质的量 n',
    GasUnknown.pressure => '求压强 P',
    GasUnknown.temperature => '求温度 T',
  };
}

const GasLawStrings gasLawStrings = GasLawStrings();
