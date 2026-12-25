import 'mole.dart';

/// 物质的量换算页的界面文案。
class MoleStrings {
  const MoleStrings();

  String get title => '物质的量换算';
  String get sectionInput => '输入已知量';
  String get sectionResult => '换算结果';
  String get molarMassLabel => '摩尔质量 M';
  String get molarMassHint => '例如 H2O 为 18，NaCl 为 58.5';
  String get emptyHint => '输入已知量后自动换算';
  String get resultMoles => '物质的量 n';
  String get resultMass => '质量 m';
  String get resultParticles => '微粒数 N';
  String get resultGasVolume => '标况下气体体积 V';
  String get formula => 'n = m / M = N / N_A = V / V_m';
  String get errorInvalid => '请输入大于 0 的数值';
  String get note =>
      '标准状况指 0 °C、101 kPa，Vm ≈ 22.4 L/mol；阿伏加德罗常数 N_A ≈ 6.022 × 10²³ mol⁻¹。气体体积换算仅适用于标准状况下的气体。';

  String knownLabel(MoleKnown known) => switch (known) {
    MoleKnown.mass => '已知质量 m',
    MoleKnown.amount => '已知物质的量 n',
    MoleKnown.particles => '已知微粒数 N',
    MoleKnown.gasVolume => '已知气体体积 V',
  };

  String knownFieldLabel(MoleKnown known) => switch (known) {
    MoleKnown.mass => '质量 m',
    MoleKnown.amount => '物质的量 n',
    MoleKnown.particles => '微粒数 N',
    MoleKnown.gasVolume => '标况下气体体积 V',
  };

  String knownUnit(MoleKnown known) => switch (known) {
    MoleKnown.mass => 'g',
    MoleKnown.amount => 'mol',
    MoleKnown.particles => '个',
    MoleKnown.gasVolume => 'L',
  };
}

const MoleStrings moleStrings = MoleStrings();
