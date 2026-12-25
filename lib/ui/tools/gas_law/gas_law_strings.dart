import '../../../l10n/app_i18n.dart';
import 'gas_law.dart';

/// 理想气体状态方程页的界面文案。
class GasLawStrings {
  GasLawStrings(this.language);

  final AppLanguage language;

  bool get _en => language == AppLanguage.en;

  String _l(String zh, String en) => _en ? en : zh;

  String get title => _l('理想气体状态方程', 'Ideal Gas Law');
  String get sectionInput => _l('输入已知量', 'Known quantities');
  String get sectionResult => _l('计算结果', 'Result');
  String get pressureLabel => _l('压强 P', 'Pressure P');
  String get volumeLabel => _l('体积 V', 'Volume V');
  String get amountLabel => _l('物质的量 n', 'Amount n');
  String get temperatureLabel => _l('温度 t', 'Temperature t');
  String get unknownBadge => _l('待求', 'Find');
  String get emptyHint =>
      _l('填写三个已知量后自动求解', 'Enter three known values to solve');
  String get resultPressure => _l('压强 P', 'Pressure P');
  String get resultVolume => _l('体积 V', 'Volume V');
  String get resultAmount => _l('物质的量 n', 'Amount n');
  String get resultTemperature => _l('温度 t', 'Temperature t');
  String get temperatureKelvinLabel => _l('热力学温度 T', 'Absolute temperature T');
  String get formula => 'PV = nRT';
  String get errorInvalid => _l(
    '已知量必须大于 0（待求量除外）',
    'Known values must be greater than 0 (except the unknown)',
  );
  String get errorTemperature => _l(
    '温度必须高于 -273.15 °C（绝对零度）',
    'Temperature must be above -273.15 °C (absolute zero)',
  );
  String get note => _l(
    'R = 8.314 kPa·L/(mol·K)，温度需用热力学温度 T(K) = t(°C) + 273.15。',
    'R = 8.314 kPa·L/(mol·K); use absolute temperature T(K) = t(°C) + 273.15.',
  );
  String get noteIdeal => _l(
    '理想气体模型忽略了分子本身的体积与分子间作用力，在高温低压下更接近真实气体。',
    'The ideal gas model ignores molecular volume and intermolecular forces; it is most accurate at high temperature and low pressure.',
  );

  String unknownLabel(GasUnknown unknown) => switch (unknown) {
    GasUnknown.volume => _l('求体积 V', 'Find volume V'),
    GasUnknown.amount => _l('求物质的量 n', 'Find amount n'),
    GasUnknown.pressure => _l('求压强 P', 'Find pressure P'),
    GasUnknown.temperature => _l('求温度 T', 'Find temperature T'),
  };
}

GasLawStrings get gasLawStrings => GasLawStrings(appLanguage);
