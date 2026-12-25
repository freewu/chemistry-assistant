import '../../../l10n/app_i18n.dart';
import 'mole.dart';

/// 物质的量换算页的界面文案。
class MoleStrings {
  MoleStrings(this.language);

  final AppLanguage language;

  bool get _en => language == AppLanguage.en;

  String _l(String zh, String en) => _en ? en : zh;

  String get title => _l('物质的量换算', 'Amount of Substance');
  String get sectionInput => _l('输入已知量', 'Known quantity');
  String get sectionResult => _l('换算结果', 'Result');
  String get molarMassLabel => _l('摩尔质量 M', 'Molar mass M');
  String get molarMassHint =>
      _l('例如 H2O 为 18，NaCl 为 58.5', 'e.g. 18 for H2O, 58.5 for NaCl');
  String get emptyHint => _l('输入已知量后自动换算', 'Enter a known value to convert');
  String get resultMoles => _l('物质的量 n', 'Amount n');
  String get resultMass => _l('质量 m', 'Mass m');
  String get resultParticles => _l('微粒数 N', 'Particles N');
  String get resultGasVolume => _l('标况下气体体积 V', 'Gas volume at STP V');
  String get formula => 'n = m / M = N / N_A = V / V_m';
  String get errorInvalid => _l('请输入大于 0 的数值', 'Enter a value greater than 0');
  String get note => _l(
    '标准状况指 0 °C、101 kPa，Vm ≈ 22.4 L/mol；阿伏加德罗常数 N_A ≈ 6.022 × 10²³ mol⁻¹。气体体积换算仅适用于标准状况下的气体。',
    'Standard conditions are 0 °C and 101 kPa, Vm ≈ 22.4 L/mol; Avogadro’s constant N_A ≈ 6.022 × 10²³ mol⁻¹. Gas volume conversion applies only to gases at STP.',
  );

  String knownLabel(MoleKnown known) => switch (known) {
    MoleKnown.mass => _l('已知质量 m', 'Known mass m'),
    MoleKnown.amount => _l('已知物质的量 n', 'Known amount n'),
    MoleKnown.particles => _l('已知微粒数 N', 'Known particles N'),
    MoleKnown.gasVolume => _l('已知气体体积 V', 'Known gas volume V'),
  };

  String knownFieldLabel(MoleKnown known) => switch (known) {
    MoleKnown.mass => _l('质量 m', 'Mass m'),
    MoleKnown.amount => _l('物质的量 n', 'Amount n'),
    MoleKnown.particles => _l('微粒数 N', 'Particles N'),
    MoleKnown.gasVolume => _l('标况下气体体积 V', 'Gas volume at STP V'),
  };

  String knownUnit(MoleKnown known) => switch (known) {
    MoleKnown.mass => 'g',
    MoleKnown.amount => 'mol',
    MoleKnown.particles => _l('个', 'particles'),
    MoleKnown.gasVolume => 'L',
  };
}

MoleStrings get moleStrings => MoleStrings(appLanguage);
